# camel-xbench Project

The **camel-xbench** project is built upon the open-source [camel](https://github.com) framework.  
It provides tools for preprocessing the **xbench** dataset and supports dataset inference within this framework.

---

## Environment Setup

```bash
conda create -n camel python=3.12
conda activate camel
pip install -r requirements.txt
```

---

## Dataset Preprocessing

Before conducting experiments, the **xbench** dataset must be preprocessed:

```bash
python ./xbench/process.py
```

Download the attachments and place the extracted files into the `xbench` directory.

After preprocessing, the directory structure should appear as follows:

```
xbench/
├── answer_attachment/
├── benchmark_attachment/
├── answer.jsonl
├── benchmark.jsonl
...
```

---

## Experiments

The framework supports **parallel processing** of benchmark tasks.

```bash
chmod +x ./xbench/run_tasks.sh
./xbench/run_tasks.sh
```

Within the `run_tasks.sh` script, you can manually configure:

- **MODEL_TYPE**: supported options include `openai`, `claude`, and `gemini`
- **IDS**: specify the problem indices
- **MAX_PROCS**: control the number of parallel processes

Example:

```bash
MODEL_TYPE="openai"   # options: openai, claude, gemini
declare -a IDS=({35..39})  # set problem indices
MAX_PROCS=4                # number of parallel processes
```

---

## Notes

- Ensure that all dependencies listed in `requirements.txt` are installed before running experiments.
- Preprocessing must be completed successfully to guarantee valid benchmarking results.

---
