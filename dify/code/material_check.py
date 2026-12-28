def main(text: str):
    required = ["申请表", "模拟身份证明", "模拟收入证明"]
    items = [s.strip() for s in text.replace("、", ",").replace("，", ",").replace("\n", ",").split(",") if s.strip()]
    missing = [x for x in required if x not in items]
    return dict(submitted="、".join(items) or "无", missing="、".join(missing) or "无",
                result="缺件" if missing else "齐全",
                advice="请补交" + "、".join(missing) if missing else "转人工核对，仅用于演练，不作审批决定")
if __name__ == "__main__":
    assert main("申请表、模拟身份证明")["missing"] == "模拟收入证明"
    assert main("申请表，模拟身份证明，模拟收入证明")["result"] == "齐全"
    assert main("未提交申请表")["result"] == "缺件"
    assert main("")["submitted"] == "无"
    print("4 checks passed")

