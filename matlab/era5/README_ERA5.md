# ERA5 测站数据处理

两个入口共用 `extract_station_profile` 读取格网，`extract_station_t2m` 将温度整理为时间表。以下为接口说明，尚未通过实际数据验证。

## 输入
- 本地测站 CSV 的表头为 Station,Lat,Lon,Height_m。每站一行，经纬度为十进制度，站高需与 z/9.80665 使用兼容的高程基准，不能直接假定椭球高等于位势高度。
- t、q 分别为气压层温度（K）与比湿（kg/kg），层坐标为 hPa 或 Pa。两者需使用相同气压层。
- sp 为地表气压（Pa），z 为静态地表位势（m²/s²），不是气压层位势。各变量可位于同一文件或不同文件。
- t2m（K）仅用于 GNSS 分支。要求常规经纬度网格，time 或 valid_time 为自 UTC 基准时刻起的数值秒、分、小时或天。多文件按时间拆分，不能重叠。
- 把 stationCSV、tFiles、qFiles、spFiles、zFile、outDir 设为本机路径变量，多文件传 string 数组。不要把真实路径、站表、数据和结果提交到 Git。

## 项目根目录调用顺序

1. addpath(genpath(fullfile(pwd,'matlab')))
2. 用 which -all 检查 calculate_era5_pwv、station_pressure、profile_to_pwv 可见。入口依赖已有版本，调用签名为 calculate_era5_pwv(time,T,q,sp,levels,H0,Hs)，sp 用 Pa，levels 用 hPa，返回含 ERA5_PWV_mm 的 timetable。
3. summary = run_era5_pwv(stationCSV,tFiles,qFiles,spFiles,zFile,outDir);
4. 输出每站 STATION_ERA5_PWV.csv 及 ERA5_summary.csv。仅保留 t/q/sp 的共同 UTC 时刻。若已有同名结果则停止，建议每次选择新目录。
5. GNSS 分支沿用 run_station_pwv 调用 extract_station_t2m。检查两个产品均为 mm、UTC 且小时定义一致，再调用 batch_compare_pwv(gnssDir,outDir,validationDir)。
