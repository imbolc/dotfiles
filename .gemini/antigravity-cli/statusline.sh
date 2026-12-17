#!/usr/bin/env sh

out=$(jq -sr '
  (.[0] | if type == "object" then . else {} end) as $d
  | (($d.workspace | if type == "object" then (.project_dir // .current_dir) else null end) // $d.cwd // "") as $dir_raw
  | ($dir_raw | if type == "string" then gsub("[\r\n]"; "") else "" end) as $dir
  | ($d.model | if type == "object" then (.display_name // .id // "") else "" end) as $model
  | ($d.cycle_mode | if type == "string" and length > 0 then . else "default" end) as $mode
  | ($d.context_window | if type == "object" and (.used_percentage | type) == "number" then (.used_percentage | floor) else 0 end) as $ctx
  | ($d.quota | if type == "object" then . else {} end) as $quota
  | [
      ["5h", $quota["gemini-5h"]],
      ["week", $quota["gemini-weekly"]]
    ]
  | map(
      select((.[1] | type) == "object" and .[1].disabled != true and (.[1].remaining_fraction | type) == "number")
      | "\(.[0]): \((.[1].remaining_fraction * 100) | floor)%"
    ) as $limits
  | (if ($limits | length) > 0 then "ctx: \($ctx)% | \($limits | join(" | "))" else "ctx: \($ctx)%" end) as $usage
  | [
      (if ($model | type) == "string" and ($model | length) > 0 then $model else empty end),
      $mode,
      $usage
    ]
  | ($dir, join(" | "))
' 2>/dev/null) || {
    printf '%s\n' 'ctx: 0%'
    exit 0
}

nl='
'
dir=${out%%"$nl"*}
rest=${out#*"$nl"}

proj=""
if [ -n "$dir" ]; then
    root=$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null)
    target=${root:-$dir}
    while [ "${target%/}" != "$target" ] && [ "$target" != "/" ]; do
        target=${target%/}
    done
    proj=${target##*/}
    [ -z "$proj" ] && proj="/"
fi

if [ -n "$proj" ]; then
    printf '%s | %s\n' "$proj" "$rest"
else
    printf '%s\n' "$rest"
fi
