#!/usr/bin/env bash
set -euo pipefail

src=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
gh_bin=${INSTALL_GH_BIN:-gh}
lock_rel=.agents/workflow.lock
installed_rel=.agents/workflow-check.installed

die() {
  echo "install.sh: $*" >&2
  exit 1
}

usage() {
  cat <<'EOF'
usage: install.sh [--target DIR] [--pack NAME]... [--agent NAME]... [--update] [--force] [--dry-run]

  --target DIR   repository to install into (default: current directory)
  --pack NAME    install a stack pack; repeat for several, omit for the core only
  --agent NAME   claude-code | codex: skill symlinks or adapter files
  --update       replace core and pack files that were not edited locally
  --force        overwrite files that differ from what the lock recorded
  --dry-run      print what would change and write nothing
EOF
}

hash_file() {
  if command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$1" | cut -d' ' -f1
  else
    sha256sum "$1" | cut -d' ' -f1
  fi
}

list_packs() {
  local dir name
  for dir in "$src"/.agents/packs/*/; do
    [ -d "$dir" ] || continue
    name=$(basename "$dir")
    case "$name" in _*) continue ;; esac
    echo "$name"
  done
}

valid_agents="claude-code codex"
mode=install
force=0
dry=0
target=.
req_packs=""
req_agents=""

while [ $# -gt 0 ]; do
  case "$1" in
    --pack) [ $# -ge 2 ] || die "--pack needs a name"; req_packs="$req_packs $2"; shift 2 ;;
    --agent) [ $# -ge 2 ] || die "--agent needs a name"; req_agents="$req_agents $2"; shift 2 ;;
    --target) [ $# -ge 2 ] || die "--target needs a directory"; target=$2; shift 2 ;;
    --update) mode=update; shift ;;
    --force) force=1; shift ;;
    --dry-run) dry=1; shift ;;
    -h | --help) usage; exit 0 ;;
    *) usage >&2; die "unknown option '$1'" ;;
  esac
done

available=$(list_packs | tr '\n' ' ')
for pack in $req_packs; do
  case " $available" in
    *" $pack "*) ;;
    *) die "unknown pack '$pack'; available packs: ${available:-none}" ;;
  esac
done
for agent in $req_agents; do
  case " $valid_agents " in
    *" $agent "*) ;;
    *) die "unknown agent '$agent'; available agents: $valid_agents" ;;
  esac
done

root=$(git -C "$target" rev-parse --show-toplevel 2>/dev/null) || die "$target is not a git repository"
command -v "$gh_bin" >/dev/null 2>&1 || die "gh (the GitHub CLI) is required by the workflow; install it first"

lock="$root/$lock_rel"
lock_field() {
  [ -f "$lock" ] || return 0
  awk -v k="$1" '$1 == k { $1 = ""; sub(/^ /, ""); print; exit }' "$lock"
}
lock_hash() {
  [ -f "$lock" ] || return 0
  awk -v p="$1" '$1 == "file" && $3 == p { print $2; exit }' "$lock"
}
lock_link() {
  [ -f "$lock" ] || return 0
  awk -v p="$1" '$1 == "link" && $3 == p { print $2; exit }' "$lock"
}

if [ "$mode" = update ] && [ ! -f "$lock" ]; then
  die "no workflow lock in $root; run the install first"
fi

union() {
  printf '%s\n' "$@" | tr ' ' '\n' | { grep -v '^$' || true; } | sort -u | tr '\n' ' ' | sed 's/ $//'
}
packs=$(union "$(lock_field packs | tr ',' ' ')" "$req_packs")
agents=$(union "$(lock_field agents | tr ',' ' ')" "$req_agents")

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
plan=$work/plan.tsv
: > "$plan"

core_skills=$( . "$src/.agents/workflow-check.conf"; printf '%s' "$core_skills" )
all_skills=""

add_file() { printf 'file\t%s\t%s\n' "$1" "$2" >> "$plan"; }

add_tree() {
  local dir=$1 prefix=$2 file
  while IFS= read -r file; do
    add_file "$file" "$prefix/${file#"$dir"/}"
  done < <(find "$dir" -type f ! -name .DS_Store | sort)
}

for skill in $core_skills; do
  add_tree "$src/.agents/skills/$skill" ".agents/skills/$skill"
  all_skills="$all_skills $skill"
done
for file in "$src"/.agents/workflow/*.md; do
  add_file "$file" ".agents/workflow/$(basename "$file")"
done
add_file "$src/scripts/workflow-check" scripts/workflow-check
add_file "$src/templates/glossary.md" .agents/templates/glossary.md
add_file "$src/templates/adr-template.md" .agents/templates/adr-template.md
add_file "$src/templates/github/before-merge.yml" .agents/templates/before-merge.yml

pack_skill_names=""
pack_stack_words=""
for pack in $packs; do
  pdir=$src/.agents/packs/$pack
  while IFS= read -r file; do
    add_file "$file" ".agents/packs/$pack/${file#"$pdir"/}"
  done < <(find "$pdir" -path "$pdir/skills" -prune -o -type f ! -name .DS_Store -print | sort)
  for sdir in "$pdir"/skills/*/; do
    [ -d "$sdir" ] || continue
    skill=$(basename "$sdir")
    add_tree "${sdir%/}" ".agents/skills/$skill"
    all_skills="$all_skills $skill"
    pack_skill_names="$pack_skill_names $skill"
  done
  words=$( . "$pdir/pack.conf"; printf '%s' "${stack_words:-}" )
  if [ -n "$words" ]; then
    pack_stack_words=${pack_stack_words:+$pack_stack_words|}$words
  fi
done

skill_dirs=""
for agent in $agents; do
  case "$agent" in
    claude-code)
      skill_dirs=".claude/skills"
      add_file "$src/adapters/claude-code/image-upload.md" .agents/adapters/claude-code/image-upload.md
      add_file "$src/adapters/claude-code/merge-guard.md" .agents/adapters/claude-code/merge-guard.md
      ;;
    codex)
      for skill in $all_skills; do
        meta=$src/adapters/codex/skills/$skill/openai.yaml
        [ -f "$meta" ] && add_file "$meta" ".agents/skills/$skill/agents/openai.yaml"
      done
      ;;
  esac
done

gen=$work/installed
{
  echo "# Generated by install.sh from the installed packs and agents; do not edit."
  echo "pack_skills='$(echo $pack_skill_names)'"
  echo "stack_words='$pack_stack_words'"
  echo "agent_skill_dirs='$skill_dirs'"
} > "$gen"
add_file "$gen" "$installed_rel"

for agent in $agents; do
  if [ "$agent" = claude-code ]; then
    for skill in $all_skills; do
      printf 'link\t%s\t%s\n' "../../.agents/skills/$skill" ".claude/skills/$skill" >> "$plan"
    done
  fi
done

actions=$work/actions.tsv
: > "$actions"
skipped=0

while IFS=$'\t' read -r kind from dest; do
  full=$root/$dest
  if [ "$kind" = file ]; then
    want=$(hash_file "$from")
    have=""
    if [ -L "$full" ] || [ -d "$full" ]; then
      have=conflict-non-file
    elif [ -f "$full" ]; then
      have=$(hash_file "$full")
    fi
    old=$(lock_hash "$dest")
    if [ -z "$have" ]; then
      action=create
      [ "$mode" = update ] && [ -n "$old" ] && action=restore
      keep=$want
    elif [ "$have" = "$want" ]; then
      action=ok
      keep=$want
    elif [ "$mode" = update ] && [ -n "$old" ] && [ "$have" = "$old" ]; then
      action=update
      keep=$want
    elif [ "$dest" = "$installed_rel" ] && [ -n "$old" ] && [ "$have" = "$old" ]; then
      action=update
      keep=$want
    elif [ "$mode" = install ] && [ -n "$old" ]; then
      action=keep
      keep=$old
    elif [ "$force" -eq 1 ]; then
      action=overwrite
      keep=$want
    else
      action=conflict
      keep=$old
    fi
  else
    want=$from
    action=create
    keep=$want
    if [ -L "$full" ]; then
      if [ "$(readlink "$full")" = "$want" ]; then
        action=ok
      elif [ "$force" -eq 1 ]; then
        action=overwrite
      else
        action=conflict
      fi
    elif [ -e "$full" ]; then
      if [ "$force" -eq 1 ]; then action=overwrite; else action=conflict; fi
    fi
  fi
  printf '%s\t%s\t%s\t%s\t%s\n' "$action" "$kind" "$from" "$dest" "$keep" >> "$actions"
done < "$plan"

removals=$work/removals.tsv
: > "$removals"
if [ "$mode" = update ] && [ -f "$lock" ]; then
  while read -r kind a b; do
    case "$kind" in
      file) dest=$b; expect=$a ;;
      link) dest=$b; expect=$a ;;
      *) continue ;;
    esac
    grep -q "	$dest	" "$actions" && continue
    full=$root/$dest
    if [ "$kind" = file ] && [ -f "$full" ] && [ "$(hash_file "$full")" = "$expect" ]; then
      printf 'remove\t%s\n' "$dest" >> "$removals"
    elif [ "$kind" = link ] && [ -L "$full" ] && [ "$(readlink "$full")" = "$expect" ]; then
      printf 'remove\t%s\n' "$dest" >> "$removals"
    elif [ -e "$full" ] || [ -L "$full" ]; then
      echo "kept $dest (no longer shipped, edited locally)"
    fi
  done < <(awk '$1 == "file" || $1 == "link"' "$lock")
fi

if [ "$mode" = install ]; then
  bad=$(awk -F'\t' '$1 == "conflict" { print "  " $4 }' "$actions")
  if [ -n "$bad" ]; then
    echo "install.sh: these files exist and are not part of an earlier install:" >&2
    echo "$bad" >&2
    die "nothing was written; remove them or pass --force to overwrite"
  fi
fi

show_diffs() {
  local from dest
  while IFS=$'\t' read -r action kind from dest keep; do
    [ "$action" = conflict ] || continue
    skipped=$((skipped + 1))
    echo "skipped $dest (edited locally; --force overwrites it):"
    if [ "$kind" = file ]; then
      diff -u --label "local/$dest" --label "shipped/$dest" "$root/$dest" "$from" || true
    fi
  done < "$actions"
}

if [ "$dry" -eq 1 ]; then
  awk -F'\t' '$1 != "ok" { print "would " $1 " " $4 }' "$actions"
  awk -F'\t' '{ print "would " $1 " " $2 }' "$removals"
  show_diffs
  exit 0
fi

backup=$work/backup
created=$work/created
mkdir -p "$backup"
: > "$created"
writes=0

backup_path() {
  local rel=$1
  if [ -e "$root/$rel" ] || [ -L "$root/$rel" ]; then
    mkdir -p "$backup/$(dirname "$rel")" || return 1
    cp -PR "$root/$rel" "$backup/$rel" || return 1
  fi
}

count_write() {
  writes=$((writes + 1))
  if [ -n "${INSTALL_FAIL_AFTER:-}" ] && [ "$writes" -gt "$INSTALL_FAIL_AFTER" ]; then
    return 1
  fi
}

make_parent() {
  local want=$1 dir top=""
  dir=$(dirname "$want")
  while [ ! -d "$dir" ]; do
    top=$dir
    dir=$(dirname "$dir")
  done
  mkdir -p "$(dirname "$want")" || return 1
  [ -z "$top" ] || printf '%s\n' "${top#"$root"/}" >> "$created"
}

place_file() {
  local from=$1 dest=$2 full=$root/$2
  count_write || return 1
  if [ -e "$full" ] || [ -L "$full" ]; then
    backup_path "$dest" || return 1
    rm -f "$full" || return 1
  else
    printf '%s\n' "$dest" >> "$created"
  fi
  make_parent "$full" || return 1
  cp -p "$from" "$full" || return 1
}

place_link() {
  local to=$1 dest=$2 full=$root/$2
  count_write || return 1
  if [ -e "$full" ] || [ -L "$full" ]; then
    backup_path "$dest" || return 1
    rm -f "$full" || return 1
  else
    printf '%s\n' "$dest" >> "$created"
  fi
  make_parent "$full" || return 1
  ln -s "$to" "$full" || return 1
}

create_missing() {
  local from=$1 dest=$2
  [ -e "$root/$dest" ] && return 0
  count_write || return 1
  make_parent "$root/$dest" || return 1
  cp "$from" "$root/$dest" || return 1
  printf '%s\n' "$dest" >> "$created"
}

apply() {
  local action kind from dest keep
  while IFS=$'\t' read -r action kind from dest keep; do
    case "$action" in
      create | restore | update | overwrite)
        if [ "$kind" = file ]; then place_file "$from" "$dest" || return 1; else place_link "$from" "$dest" || return 1; fi
        ;;
    esac
  done < "$actions"
  while IFS=$'\t' read -r action dest; do
    [ "$action" = remove ] || continue
    count_write || return 1
    backup_path "$dest" || return 1
    rm -f "$root/$dest" || return 1
  done < "$removals"
  if [ "$mode" = install ]; then
    create_missing "$src/templates/workflow-check.conf" .agents/workflow-check.conf || return 1
    create_missing "$src/templates/project.md" .agents/project.md || return 1
    create_missing "$src/templates/environment.example.md" .agents/environment.example.md || return 1
    if ! grep -qxF '.agents/environment.local.md' "$root/.gitignore" 2>/dev/null; then
      backup_path .gitignore || return 1
      [ -e "$root/.gitignore" ] || printf '%s\n' .gitignore >> "$created"
      if [ -s "$root/.gitignore" ] && [ -n "$(tail -c1 "$root/.gitignore")" ]; then
        printf '\n' >> "$root/.gitignore" || return 1
      fi
      printf '.agents/environment.local.md\n' >> "$root/.gitignore" || return 1
    fi
  fi
  count_write || return 1
  backup_path "$lock_rel" || return 1
  [ -e "$lock" ] || printf '%s\n' "$lock_rel" >> "$created"
  {
    echo "# spec-to-ship workflow lock; written by install.sh"
    echo "version $(git -C "$src" describe --tags --always 2>/dev/null || echo unversioned)"
    echo "commit $(git -C "$src" rev-parse HEAD 2>/dev/null || echo unknown)"
    echo "packs $(echo $packs | tr ' ' ',')"
    echo "agents $(echo $agents | tr ' ' ',')"
    awk -F'\t' '$1 != "conflict" || $5 != "" { if ($2 == "file") { print "file " $5 " " $4 } else { print "link " $3 " " $4 } }' "$actions" | sort -k3
  } > "$work/lock.new" || return 1
  make_parent "$lock" || return 1
  cp "$work/lock.new" "$lock" || return 1
}

rollback() {
  local rel file
  while IFS= read -r rel; do
    [ -n "$rel" ] && rm -rf "${root:?}/$rel"
  done < "$created"
  if [ -d "$backup" ]; then
    while IFS= read -r file; do
      rel=${file#"$backup"/}
      mkdir -p "$(dirname "$root/$rel")"
      rm -rf "${root:?}/$rel"
      cp -PR "$file" "$root/$rel"
    done < <(find "$backup" \( -type f -o -type l \))
  fi
}

if ! apply; then
  rollback
  die "install failed; every change was rolled back"
fi

if [ "$mode" = update ] && [ -s "$removals" ]; then
  while IFS=$'\t' read -r action dest; do
    dir=$(dirname "$root/$dest")
    while [ "$dir" != "$root" ] && rmdir "$dir" 2>/dev/null; do dir=$(dirname "$dir"); done
  done < "$removals"
fi

awk -F'\t' '$1 != "ok" && $1 != "conflict" { n[$1]++ } END { for (a in n) print a ": " n[a] }' "$actions" | sort
[ -s "$removals" ] && echo "removed: $(wc -l < "$removals" | tr -d ' ')"
show_diffs
if [ "$skipped" -gt 0 ]; then
  echo "install.sh: $skipped file(s) skipped; the rest was applied" >&2
  exit 2
fi
echo "install.sh: done ($mode, packs: ${packs:-none}, agents: ${agents:-none})"
