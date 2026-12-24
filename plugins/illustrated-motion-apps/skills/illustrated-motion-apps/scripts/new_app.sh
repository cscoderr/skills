#!/bin/zsh
# new_app.sh <folder> [org]
# Creates a Flutter app in <folder> (which must not exist yet) from the starter:
# the motion clock, canvas stage, art engine, demo mode and tests, with a small
# sample scene to replace.
set -e
[[ -n "$1" ]] || { echo "usage: new_app.sh <folder> [org]"; exit 1; }
dir=${1:a}; org=${2:-com.example}; name=${dir:t}; here=${0:A:h}
[[ "$name" =~ '^[a-z][a-z0-9_]*$' ]] || { echo "The folder name must be a Dart package name, like my_app."; exit 1; }
[[ ! -e "$dir" ]] || { echo "$dir already exists. Copy what you need from ${here:h}/assets/starter instead."; exit 1; }
flutter create --platforms=ios,android --org "$org" --project-name "$name" --empty "$dir" >/dev/null
cp -R "$here/../assets/starter/"* "$dir/"
sed -i '' "s/^name: starter/name: $name/" "$dir/pubspec.yaml"
grep -rl 'package:starter/' "$dir/test" "$dir/tool" | while read -r f; do sed -i '' "s#package:starter/#package:$name/#" "$f"; done
cd "$dir" && flutter pub get >/dev/null
echo "Created $dir. Check it with: cd $dir && flutter analyze && flutter test"
