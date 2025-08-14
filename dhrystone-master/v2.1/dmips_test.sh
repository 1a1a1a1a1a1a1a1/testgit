#!/bin/bash

# 获取逻辑核心数
N=$(nproc)
echo "=== 开始DMIPS测试 (使用$N个核心) ==="

# 设置性能模式
if [ -f /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor ]; then
    echo "设置CPU为性能模式..."
    for gov in /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor; do
        echo performance | sudo tee $gov > /dev/null
    done
fi

# 预热运行
echo "预热CPU..."
./dhrystone > /dev/null

# 正式测试
echo "启动$N个并行测试..."
start_time=$(date +%s.%N)

for i in $(seq 1 $N); do
  ./dhrystone > /dev/null 2>&1 &
done

# 等待所有任务完成
wait
end_time=$(date +%s.%N)

# 计算总耗时
T=$(echo "$end_time - $start_time" | bc)
echo "总耗时: ${T}秒"

# 计算总DMIPS
Total_Dhrystones=$(echo "$N * 50000000" | bc)  # 每个实例5千万次迭代
Dhrystones_per_Second=$(echo "scale=2; $Total_Dhrystones / $T" | bc)
DMIPS=$(echo "scale=2; $Dhrystones_per_Second / 1757" | bc)

# 输出结果
echo "=== 测试结果 ==="
echo "总Dhrystones数: $Total_Dhrystones"
echo "每秒Dhrystones: $Dhrystones_per_Second"
echo "系统总DMIPS: $DMIPS"
echo "核心数量: $N"
echo "单核平均DMIPS: $(echo "scale=2; $DMIPS / $N" | bc)"

# 恢复节能模式
if [ -f /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor ]; then
    echo "恢复CPU节能模式..."
    for gov in /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor; do
        echo powersave | sudo tee $gov > /dev/null
    done
fi
