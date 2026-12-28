# 实验流程与接口

以下按文件和函数的依赖关系整理。未运行计算。阶段 2 和 3 可以分别准备，在阶段 4 汇合。

## 1 · PPP 与测站清单

[批处理](../scripts/PPP/batch_ppp.sh) 按年积日查找短文件名的日观测文件并调用 pdp3。配置、精密产品环境和输出位置由运行方准备。脚本按进程退出状态计数，未验证对流层输出是否完整。

下一步需要自行建立本地清单，每个测站文件一行，字段为 Station、File、Lat、Lon。同站坐标须一致。File 指向 PRIDE 对流层输出。另需明确延迟单位 m 或 mm，以及从文件时间加到 UTC 的秒数 toUTC。单次调用只支持一个偏移量。

## 2 · GNSS 反演

[测站入口](../matlab/run_station_pwv.m) 调用[批量提取](../matlab/troposphere/batch_extract_zwd.m)。后者检查表头，按第 8、9 列相加，转换为米，在 UTC 小时起点标记该小时均值，记录历元数 N。重复历元会报错，缺测小时补空。需核对 PRIDE 版本和列序。未设置收敛期或最低覆盖率筛选。

[温度读取](../matlab/era5/extract_station_t2m.m) 复用[格网读取函数](../matlab/era5/extract_station_profile.m)，按测站双线性插值，返回唯一 UTC 时间索引及 T2M_K 列。

测站入口按整点精确匹配，使用 [Bevis 模型与转换函数](../matlab/retrieval/zwd_to_pwv.m)，输出 `<Station>_GNSS_PWV.csv`，包含 GNSS_PWV_mm。小时均值与整点温度的代表时段应在实验记录中说明。单日提取函数和 run_gnss_pwv 是独立工具，无需重复串联。

## 3 · ERA5 对照序列

[积分入口](../matlab/era5/calculate_era5_pwv.m) 接收时间、温度 K、比湿 kg/kg、地面气压 Pa、气压层 hPa、格网与测站高度 m。温度和比湿均按时间 × 气压层排列。高度基准须一致。

[ERA5 批处理](../matlab/era5/run_era5_pwv.m) 使用独立站表 Station、Lat、Lon、Height_m，每站一行。两套清单须保持站名和坐标一致。按 t、q、sp 的 UTC 交集计算，输出 `<Station>_ERA5_PWV.csv` 与 `ERA5_summary.csv`。积分允许近地面外推，应记录廓线覆盖情况。详见[输入要求](../matlab/era5/README_ERA5.md)。

## 4 · 匹配与统计

[批量比较](../matlab/validation/batch_compare_pwv.m) 按站名配对。两侧 CSV 需恢复为同一时间基准、无重复时刻的 timetable。仅使用双方均有效的交集，至少 10 对。差值方向为 GNSS 减 ERA5。统计包括 N、Bias、RMSE、MAE、STD、R 和 MAPE，MAPE 仅使用正的 ERA5 值。

缺少对照文件或单站失败时可能跳过该站，需核对汇总表与清单。GNSS 反演也依赖 ERA5 温度，故此处衡量一致性，不能单独证明独立精度。

## 5 · 绘图交接

将比较输出目录设为仓库相对路径 `results/validation/`，使[绘图入口](../matlab/run_visualization.m) 能找到 `*_matched.csv` 和 `PWV_statistics.csv`。图件写入 `results/figures/`。使用新的结果目录，避免旧图被跳过或混入其他批次。MATLAB 需能找到各子目录函数。
