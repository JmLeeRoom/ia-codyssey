#!/usr/bin/env bash

set -eu

if [ "$#" -ne 2 ]; then
  printf 'Usage: %s <raw-log> <sanitized-log>\n' "$0" >&2
  exit 2
fi

input_file="$1"
output_file="$2"

case "$input_file" in
  logs/raw/*.txt)
    input_name="${input_file#logs/raw/}"
    case "$input_name" in
      ""|*/*)
        printf 'Input must be a .txt file directly under logs/raw/.\n' >&2
        exit 1
        ;;
    esac
    ;;
  *)
    printf 'Input must be a .txt file directly under logs/raw/.\n' >&2
    exit 1
    ;;
esac

case "$output_file" in
  logs/*.txt)
    output_name="${output_file#logs/}"
    case "$output_name" in
      ""|*/*)
        printf 'Output must be a .txt file directly under logs/.\n' >&2
        exit 1
        ;;
    esac
    ;;
  *)
    printf 'Output must be a .txt file directly under logs/.\n' >&2
    exit 1
    ;;
esac

if [ ! -d "logs" ] || [ -L "logs" ]; then
  printf 'logs/ must be a real directory, not a symbolic link.\n' >&2
  exit 1
fi

if [ ! -d "logs/raw" ] || [ -L "logs/raw" ]; then
  printf 'logs/raw/ must be a real directory, not a symbolic link.\n' >&2
  exit 1
fi

if [ ! -f "$input_file" ] || [ -L "$input_file" ]; then
  printf 'Input log not found: %s\n' "$input_file" >&2
  exit 1
fi

if [ -L "$output_file" ]; then
  printf 'Refusing to overwrite a symbolic link: %s\n' "$output_file" >&2
  exit 1
fi

if [ -e "$output_file" ] && [ ! -f "$output_file" ]; then
  printf 'Output exists but is not a regular file: %s\n' "$output_file" >&2
  exit 1
fi

if [ -e "$output_file" ] && [ "$input_file" -ef "$output_file" ]; then
  printf 'Input and output refer to the same file.\n' >&2
  exit 1
fi

mask_user="${USER:-}"
mask_host="$(hostname 2>/dev/null || true)"
mask_host_short="${mask_host%%.*}"
mask_home="${HOME:-}"
temporary_file="$(mktemp "${output_file}.tmp.XXXXXX")"

trap 'rm -f "$temporary_file"' EXIT HUP INT TERM

awk \
  -v mask_user="$mask_user" \
  -v mask_host="$mask_host" \
  -v mask_host_short="$mask_host_short" \
  -v mask_home="$mask_home" '
  function replace_exact(text, needle, replacement, position) {
    if (needle == "") {
      return text
    }
    while ((position = index(text, needle)) > 0) {
      text = substr(text, 1, position - 1) replacement substr(text, position + length(needle))
    }
    return text
  }
  {
    line = $0
    sub(/\r$/, "", line)
    line = replace_exact(line, mask_home, "[HOME]")
    if (mask_user != "" && mask_host != "") {
      line = replace_exact(line, mask_user "@" mask_host, "[USER]@[HOST]")
    }
    if (mask_user != "" && mask_host_short != "" && mask_host_short != mask_host) {
      line = replace_exact(line, mask_user "@" mask_host_short, "[USER]@[HOST]")
    }
    print line
  }
' "$input_file" > "$temporary_file"

mv "$temporary_file" "$output_file"
trap - EXIT HUP INT TERM

printf 'Sanitized copy created: %s\n' "$output_file"
printf 'Automatic masking is limited. Open the file and inspect every line before Git staging.\n'
