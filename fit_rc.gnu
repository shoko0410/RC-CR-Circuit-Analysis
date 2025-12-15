# 1. 出力設定 (画像を保存)
set terminal pngcairo size 800,600 enhanced font 'Arial,10'
set output "RC_Fitting_Result.png"

# 2. データファイルの設定
set datafile separator ","
DATAFILE = "plot_2025_12_15.csv"

# 3. フィッティング関数の定義 (RC回路: ローパスフィルタ)
# x = 角周波数 omega [rad/s]
# y = 出力電圧 Vo [V]
# Vi: 入力電圧
# wc: カットオフ角周波数

Vi = 10.0   # 初期推定値
wc = 2000.0 # 初期推定値 (300Hz付近で電圧が落ち始めているため)

# ローパスフィルタの理論式 (CR回路とは式が異なります)
# Vo = Vi / sqrt(1 + (w/wc)^2)
g(x) = Vi / sqrt(1 + (x/wc)**2)

# 4. フィッティング実行 (2列目:omega, 4列目:RC出力 を使用)
# ※ ここが重要: using 2:4 に変更されています
fit g(x) DATAFILE using 2:4 via Vi, wc

# 5. 結果の計算 (使用した抵抗 R = 51kΩ)
R = 51000.0
# カットオフ周波数の関係式 wc = 1/RC より
C_calc = 1.0 / (wc * R)

# 6. 結果を画面に出力
print "========================================="
print " RC Circuit Analysis (Low-Pass Filter)"
print "========================================="
print sprintf(" Fitted Input Voltage (Vi) = %.4f V", Vi)
print sprintf(" Cutoff Angular Freq (wc)  = %.4f rad/s", wc)
print sprintf(" Resistance (R)            = %.1f Ohm", R)
print "-----------------------------------------"
print sprintf(" Calculated Capacitance (C)= %.4e F", C_calc)
print sprintf("                           = %.2f nF", C_calc * 1e9)
print "========================================="

# 7. グラフ描画
set logscale xy
set grid mxtics mytics
set title "RC Low-Pass Filter Frequency Response"
set xlabel "Angular Frequency [rad/s]"
set ylabel "Output Voltage [V]"
set key bottom left

# データ範囲設定
set xrange [50:1000000] 
set yrange [0.1:15]

# プロット実行 (4列目のデータを使用)
plot DATAFILE using 2:4 title "Measured Data (RC)" pointtype 7 pointsize 1.5 linecolor rgb "blue", \
     g(x) title sprintf("Fit Curve (wc=%.1f)", wc) lw 2 linecolor rgb "red"