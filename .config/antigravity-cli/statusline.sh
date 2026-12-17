#!/usr/bin/env sh

out=$(jq -sr '
  def fmt_delta:
    floor
    | if . < 0 then 0 else . end
    | if . >= 86400 then "\(. / 86400 | floor)d\(. % 86400 / 3600 | floor)h"
      elif . >= 3600 then "\(. / 3600 | floor)h\(. % 3600 / 60 | floor)m"
      else "\(. / 60 | floor)m" end;
  def parse_iso:
    (try (
      capture("^(?<dt>[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2})(?:\\.[0-9]+)?(?<tz>[Zz]|(?<s>[+-])(?<h>[0-9]{2}):(?<m>[0-9]{2}))$")
      | ("\(.dt)Z" | fromdateiso8601)
        - (if (.tz == "Z" or .tz == "z") then 0
           else (if .s == "+" then 1 else -1 end) * ((.h | tonumber) * 3600 + (.m | tonumber) * 60) end)
    ) catch null) // null;
  def reset_delta:
    (if (.reset_time | type) == "string" then
       (.reset_time | parse_iso | if . != null and . > 946684800 then . - now else null end)
     else null end)
    // (if (.reset_in_seconds | type) == "number" and .reset_in_seconds > 0 then .reset_in_seconds else null end)
    | if . != null then " (\(fmt_delta))" else "" end;

  (.[0] | if type == "object" then . else {} end) as $d
  | ([$d.workspace.current_dir?, $d.cwd, $d.workspace.project_dir?] | map(select(type == "string" and length > 0)) | first // "") as $dir_raw
  | ($dir_raw | gsub("[\r\n]"; "") | sub("^file://"; "")) as $dir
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
      | "\(.[0]): \((.[1].remaining_fraction * 100) | floor)%\(.[1] | reset_delta)"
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
    root=""
    main=""
    if git_out=$(git -C "$dir" rev-parse --path-format=absolute --show-toplevel --git-common-dir 2>/dev/null); then
        root=${git_out%%"$nl"*}
        common=${git_out#*"$nl"}
        case $common in
            */.git) main=${common%/.git} ;;
        esac
    fi
    target=${root:-$dir}
    while [ "${target%/}" != "$target" ] && [ "$target" != "/" ]; do
        target=${target%/}
    done
    if [ -n "$main" ]; then
        case $target in
            "$main"/*) proj="${main##*/}/${target#"$main/"}" ;;
        esac
    fi
    if [ -z "$proj" ]; then
        proj=${target##*/}
        [ -z "$proj" ] && proj="/"
    fi
fi

if [ -n "$proj" ]; then
    printf '%s | %s\n' "$proj" "$rest"
else
    printf '%s\n' "$rest"
fi
