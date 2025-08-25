# #!/bin/bash
# PYTHON_SCRIPT="examples/workforce/eigent.py" 

# # Specify the model type you want to run, either 'claude' or 'gemini' or 'openai'
# MODEL_TYPE="openai"
# CURRENT_TIME=$(date +"%Y%m%d_%H%M%S")

# # Iterate over the problem idx (tasks)
# for idx in {6..6}
# do
#     echo "Running task with idx = $idx using model $MODEL_TYPE"
#     python $PYTHON_SCRIPT $idx $MODEL_TYPE $CURRENT_TIME
#     # Check if the previous command ran successfully
#     if [ $? -eq 0 ]; then
#         echo "Task $idx completed successfully!"
#     else
#         echo "Task $idx failed."
#     fi
# done

# echo "All tasks have been processed."

#!/bin/bash

# # 项目根目录（包含 camel/ 的那一层）
# PROJECT_ROOT="/home/ubuntu/qmwu"

# # Python 脚本（注意带 camel/）
# PYTHON_SCRIPT="camel/examples/workforce/eigent.py"

# MODEL_TYPE="openai"
# CURRENT_TIME=$(date +"%Y%m%d_%H%M%S")

# # 把项目根目录加入 PYTHONPATH
# export PYTHONPATH="$PROJECT_ROOT:$PYTHONPATH"

# for idx in {6..6}
# do
#     echo "Running task with idx = $idx using model $MODEL_TYPE"
#     python "$PROJECT_ROOT/$PYTHON_SCRIPT" "$idx" "$MODEL_TYPE" "$CURRENT_TIME"

#     if [ $? -eq 0 ]; then
#         echo "Task $idx completed successfully!"
#     else
#         echo "Task $idx failed."
#     fi
# done

# echo "All tasks have been processed."

#!/usr/bin/env bash
set -euo pipefail
set -m
trap 'echo "SIGINT caught, killing process group..."; kill 0' INT TERM
trap 'kill 0' EXIT

# ====== 配置（注意这两行）======
PROJECT_ROOT="/home/ubuntu/qmwu/camel"          # 指向外层 camel 目录（其下有内层包 camel/）
PYTHON_SCRIPT="examples/workforce/eigent.py"     # 脚本在外层 camel/examples/...

MODEL_TYPE="gemini"
CURRENT_TIME=$(date +"%Y%m%d_%H%M%S")
declare -a IDS=({1..1})
MAX_PROCS=2

# ====== 环境 ======
export PYTHONPATH="${PROJECT_ROOT}${PYTHONPATH:+:$PYTHONPATH}"
export PYTHONNOUSERSITE=1
PYTHON_BIN="${PYTHON_BIN:-python}"

cd "$PROJECT_ROOT"
echo "Starting parallel run: CURRENT_TIME=$CURRENT_TIME  MODEL=$MODEL_TYPE  MAX_PROCS=$MAX_PROCS"
echo "PWD=$(pwd)"
echo "PYTHONPATH=$PYTHONPATH"

# 并发清理
pids=()
cleanup(){ for pid in "${pids[@]:-}"; do kill -TERM "$pid" 2>/dev/null || true; done; wait || true; }
trap cleanup INT TERM EXIT

run_one() {
  local idx="$1"
  echo "[$(date '+%F %T')] Starting idx=$idx model=$MODEL_TYPE"
  # 直接按文件路径运行（不要 -m）
  "$PYTHON_BIN" "$PROJECT_ROOT/$PYTHON_SCRIPT" "$idx" "$MODEL_TYPE" "$CURRENT_TIME"
  local s=$?
  if [[ $s -eq 0 ]]; then
    echo "[$(date '+%F %T')] Task $idx completed successfully!"
  else
    echo "[$(date '+%F %T')] Task $idx FAILED with code $s"
  fi
  return $s
}

# 并发调度
for idx in "${IDS[@]}"; do
  run_one "$idx" & pids+=("$!")
  while ((${#pids[@]} >= MAX_PROCS)); do
    if wait -n 2>/dev/null; then :; else ((${#pids[@]})) && wait "${pids[0]}" || true; fi
    alive=(); for pid in "${pids[@]}"; do kill -0 "$pid" 2>/dev/null && alive+=("$pid"); done
    pids=("${alive[@]}")
  done
done
wait
trap - INT TERM EXIT
echo "All tasks have been processed."
