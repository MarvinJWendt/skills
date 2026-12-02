#!/usr/bin/env bash
# Draws boxes, arrows, text labels and redactions onto an image with ImageMagick.
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source-path=SCRIPTDIR source=lib.sh
source "${script_dir}/lib.sh"

usage() {
	cat <<-EOF
		Usage: $(basename "$0") [options] <input> <output> <shape>...

		Annotates <input> and writes the result to <output>. Coordinates are pixels in the
		input image; pass --scale when you read them off a downscaled preview.

		Shapes:
		  box    X1,Y1,X2,Y2 [label]   Outlined rectangle, label sitting on its top edge
		  arrow  X1,Y1,X2,Y2 [label]   Arrow from X1,Y1 to the head at X2,Y2, label centered on the tail
		  text   X,Y label             Label with its top-left corner at X,Y
		  redact X1,Y1,X2,Y2           Solid black rectangle over something private

		Labels are pills: white bold text on the annotation color, sized to the text and
		kept inside the image.

		Options:
		  -s, --scale <factor>    Multiply every coordinate by this factor (default 1)
		  -c, --color <color>     Annotation color (default #ff2d55)
		  -w, --stroke <px>       Line width (default: image width / 480, at least 3)
		  -p, --pointsize <pt>    Label size (default: image width / 70, at least 14)
		  -f, --font <file>       Font file for labels (default: DejaVu Sans Bold when found)
		  -h, --help              Show this help
		  -v, --verbose           Print what is happening in detail
		  -n, --dry-run           Show the final magick command without writing <output>

		Example:
		  $(basename "$0") --scale 1.92 shot.png out.png \\
		    box 360,268,1340,362 'Issue title' \\
		    arrow 1300,780,1130,860 'Fails here' \\
		    redact 20,80,180,100
	EOF
}

# calc <awk expression> [var=value]... — floating point math, printed rounded to an integer.
calc() {
	local expr="$1"
	shift
	awk "$@" "BEGIN { v = ${expr}; printf \"%d\", (v < 0 ? v - 0.5 : v + 0.5) }"
}

# coords <spec> <count> — validates "X,Y[,X,Y]" and prints the scaled numbers space-separated.
coords() {
	local spec="$1" count="$2" n out="" i
	local -a parts
	IFS=, read -r -a parts <<<"$spec"
	((${#parts[@]} == count)) || die "Expected ${count} comma-separated numbers" "got '${spec}'"
	for i in "${parts[@]}"; do
		[[ $i =~ ^-?[0-9]+(\.[0-9]+)?$ ]] || die "Not a number: ${i}" "in '${spec}'"
		n="$(calc "c * s" -v c="$i" -v s="$scale")"
		out+="${n} "
	done
	printf '%s' "${out% }"
}

# make_label <text> — renders a pill into the temp dir and sets label_file, label_w, label_h.
make_label() {
	label_count=$((label_count + 1))
	label_file="${tmp_dir}/label-${label_count}.png"
	local -a font_args=()
	[[ -n $font ]] && font_args=(-font "$font")
	magick -background "$color" -fill white "${font_args[@]}" -pointsize "$pointsize" \
		label:"$1" -bordercolor "$color" -border "${pad_x}x${pad_y}" "$label_file"
	read -r label_w label_h <<<"$(magick identify -format '%w %h' "$label_file")"
}

# place_label <x> <y> — composites the last rendered label at x,y, clamped inside the image.
place_label() {
	local x="$1" y="$2"
	((x > img_w - label_w)) && x=$((img_w - label_w))
	((y > img_h - label_h)) && y=$((img_h - label_h))
	((x < 0)) && x=0
	((y < 0)) && y=0
	debug "label ${label_file##*/} ${label_w}x${label_h} at ${x},${y}"
	composites+=("$label_file" -geometry "+${x}+${y}" -composite)
}

main() {
	local input="" output="" font="" color="#ff2d55" scale=1 stroke="" pointsize=""

	while [[ $# -gt 0 && -z $output ]]; do
		case "$1" in
		-h | --help)
			usage
			exit 0
			;;
		-v | --verbose) verbose=1 ;;
		-n | --dry-run) dry_run=1 ;;
		-s | --scale)
			scale="${2:?--scale needs a value}"
			shift
			;;
		-c | --color)
			color="${2:?--color needs a value}"
			shift
			;;
		-w | --stroke)
			stroke="${2:?--stroke needs a value}"
			shift
			;;
		-p | --pointsize)
			pointsize="${2:?--pointsize needs a value}"
			shift
			;;
		-f | --font)
			font="${2:?--font needs a value}"
			shift
			;;
		-*) die "Unknown option: $1" ;;
		*) if [[ -z $input ]]; then input="$1"; else output="$1"; fi ;;
		esac
		shift
	done

	need magick awk
	[[ -n $output && $# -gt 0 ]] || {
		usage >&2
		exit 1
	}
	need_file "$input" "input image"
	[[ $scale =~ ^[0-9]+(\.[0-9]+)?$ ]] || die "--scale must be a number" "got $scale"

	local img_w img_h
	read -r img_w img_h <<<"$(magick identify -format '%w %h' "${input}[0]")"
	[[ -n $stroke ]] || stroke="$(calc 'w / 480 < 3 ? 3 : w / 480' -v w="$img_w")"
	[[ -n $pointsize ]] || pointsize="$(calc 'w / 70 < 14 ? 14 : w / 70' -v w="$img_w")"
	if [[ -z $font ]] && have fc-match; then
		font="$(fc-match -f '%{file}' 'DejaVu Sans:bold' 2>/dev/null || true)"
		[[ $font == *DejaVu* ]] || font=""
	fi
	local pad_x pad_y radius
	pad_x="$(calc 'p * 0.45' -v p="$pointsize")"
	pad_y="$(calc 'p * 0.25' -v p="$pointsize")"
	radius=$((stroke * 2))
	debug "image ${img_w}x${img_h} scale=${scale} stroke=${stroke} pointsize=${pointsize} font=${font:-magick default}"

	tmp_dir="$(mktemp -d)"
	trap 'rm -rf "$tmp_dir"' EXIT

	local -a strokes=() fills=() composites=()
	local label_count=0 label_file label_w label_h kind x1 y1 x2 y2 text
	while [[ $# -gt 0 ]]; do
		kind="$1"
		shift
		text=""
		case "$kind" in
		box | arrow | redact)
			[[ $# -gt 0 ]] || die "${kind} needs X1,Y1,X2,Y2"
			read -r x1 y1 x2 y2 <<<"$(coords "$1" 4)"
			shift
			if [[ $kind != redact && $# -gt 0 && ! $1 =~ ^(box|arrow|text|redact)$ ]]; then
				text="$1"
				shift
			fi
			;;
		text)
			[[ $# -ge 2 ]] || die "text needs X,Y and a label"
			read -r x1 y1 <<<"$(coords "$1" 2)"
			text="$2"
			shift 2
			;;
		*) die "Unknown shape: ${kind}" "use box, arrow, text or redact" ;;
		esac
		debug "${kind} ${x1},${y1}${x2:+,${x2},${y2}}${text:+ \"${text}\"}"

		case "$kind" in
		box)
			strokes+=(-draw "roundrectangle ${x1},${y1} ${x2},${y2} ${radius},${radius}")
			if [[ -n $text ]]; then
				make_label "$text"
				local ly=$((y1 - label_h - stroke / 2))
				((ly < 0)) && ly=$((y2 + stroke / 2))
				place_label $((x1 - stroke / 2)) "$ly"
			fi
			;;
		arrow)
			# The line stops inside the head, so its square end never pokes past the tip.
			local geom
			geom="$(awk -v x1="$x1" -v y1="$y1" -v x2="$x2" -v y2="$y2" -v s="$stroke" 'BEGIN {
				dx = x2 - x1; dy = y2 - y1; len = sqrt(dx * dx + dy * dy)
				if (len == 0) exit 1
				ux = dx / len; uy = dy / len; hl = s * 4.5; hw = s * 2.5
				bx = x2 - hl * ux; by = y2 - hl * uy
				printf "%d,%d %d,%d %d,%d %d,%d", bx + 0.3 * hl * ux, by + 0.3 * hl * uy,
					bx - hw * uy, by + hw * ux, bx + hw * uy, by - hw * ux, x2, y2
			}')" || die "arrow needs two different points" "got ${x1},${y1} and ${x2},${y2}"
			local line_end left right
			read -r line_end left right _ <<<"$geom"
			strokes+=(-draw "line ${x1},${y1} ${line_end}")
			fills+=(-draw "polygon ${x2},${y2} ${left} ${right}")
			if [[ -n $text ]]; then
				make_label "$text"
				place_label $((x1 - label_w / 2)) $((y1 - label_h / 2))
			fi
			;;
		text)
			make_label "$text"
			place_label "$x1" "$y1"
			;;
		redact)
			fills+=(-fill black -draw "rectangle ${x1},${y1} ${x2},${y2}" -fill "$color")
			;;
		esac
		x2=""
		y2=""
	done

	local -a cmd=(magick "$input")
	((${#strokes[@]})) && cmd+=(-fill none -stroke "$color" -strokewidth "$stroke" "${strokes[@]}")
	((${#fills[@]})) && cmd+=(-stroke none -fill "$color" "${fills[@]}")
	((${#composites[@]})) && cmd+=("${composites[@]}")
	cmd+=("$output")

	run "${cmd[@]}"
	((dry_run)) || success "Annotated ${output}" "$(value "${img_w}x${img_h}")" >&2
}

main "$@"
