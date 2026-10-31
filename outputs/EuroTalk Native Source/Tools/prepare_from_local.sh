#!/bin/zsh
set -euo pipefail

root="${0:A:h:h}"
workspace="${root:h:h}"
recovery="${EUROTALK_RECOVERY:-${workspace}/EuroTalk Source Recovery/Windows}"
disc="${EUROTALK_DISC:-${workspace}/EuroTalk Data/Disc/data}"

if [[ ! -d "$recovery/forms" || ! -d "$disc" ]]; then
  print -u2 "Не найдены восстановленные данные EuroTalk. Сначала извлеките ISO в outputs/EuroTalk Data и восстановите формы."
  exit 2
fi

python_bin="${PYTHON_BIN:-python3}"
if [[ "$python_bin" == "python3" && -x "$HOME/.pyenv/versions/3.11.6/bin/python" ]]; then
  python_bin="$HOME/.pyenv/versions/3.11.6/bin/python"
fi
EUROTALK_RECOVERY="$recovery" EUROTALK_DISC="$disc" "$python_bin" "$root/Tools/prepare.py"
print "Ресурсы подготовлены. Теперь запустите Tools/build.sh."
