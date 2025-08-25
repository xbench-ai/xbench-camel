import pandas as pd
import json
import numpy as np
import re

file_path = './xbench/xbench_new.csv'

# 字段名
problem_col = '题目描述'
attachment_col = '题目附件'
answer_col = '参考答案'
answer_attachment_col = '参考答案附件'
evaluation_col = '评判标准'

def split_attachments(s):
    """分割附件列为列表，支持空/缺失处理"""
    if pd.isnull(s) or str(s).strip() == "":
        return []
    return [x.strip() for x in str(s).split(",") if x.strip() != ""]

def safe_value(x):
    """把NaN、空字符串统一成None，其它照常返回"""
    if pd.isnull(x) or (isinstance(x, float) and np.isnan(x)):
        return None
    x = str(x)
    return x if x.strip() != "" else None

def is_chinese(text):
    """简单的中文检测函数，如果包含中文字符，返回True"""
    return bool(re.search(r'[\u4e00-\u9fa5]', text))

df = pd.read_csv(file_path, encoding='utf-8')

with open('./xbench/benchmark.jsonl', 'w', encoding='utf-8') as f_bench, \
     open('./xbench/answer.jsonl', 'w', encoding='utf-8') as f_ans:

    idx = 0
    for _, row in df.iterrows():
        problem = safe_value(row[problem_col])
        if not problem:  
            continue
        idx += 1

        # 处理题目附件
        attachments = split_attachments(row[attachment_col])

        # 判断题目是否为中文，并构造相应的字典
        if is_chinese(problem):
            problem_zh = problem
            problem_en = None
        else:
            problem_zh = None
            problem_en = problem

        # 处理答案、附件和评判标准
        answer = safe_value(row[answer_col])
        answer_attachments = split_attachments(row[answer_attachment_col])
        evaluation = safe_value(row[evaluation_col]) if evaluation_col in row else None

        bench_out = {
            "idx": idx,
            "problem_zh": problem_zh,
            "problem_en": problem_en,
            "attachment": attachments
        }
        ans_out = {
            "idx": idx,
            "answer": answer,
            "answer_attachment": answer_attachments,
            "evaluation": evaluation
        }

        f_bench.write(json.dumps(bench_out, ensure_ascii=False) + '\n')
        f_ans.write(json.dumps(ans_out, ensure_ascii=False) + '\n')

print("转换完成！请检查 benchmark.jsonl 和 answer.jsonl。")
