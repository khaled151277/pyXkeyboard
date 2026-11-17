#!/bin/bash
# تشغيل البرنامج مباشرة من نفس المجلد دون الحاجة لتثبيت حزمة دبيان

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$DIR"

python3 pyxkeyboard.py "$@"
exit $?
