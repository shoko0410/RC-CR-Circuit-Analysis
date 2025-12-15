# 1. 出力設定 (画像を保存)
# フォントは環境に合わせて変更してください (例: Arial, Meiryoなど)
set terminal pngcairo size 800,600 enhanced font 'Arial,10'
set output "CR_Fitting_Result.png"

# 2. データファイルの設定
set datafile separator ","
DATAFILE = "plot_2025_12_15.csv"

# 3. フィッティング関数の定義 (実験テキスト 式3)
# x = 角周波数 omega [rad/s]
# y = 出力電圧 Vo [V]
# Vi: 入力電圧 (フィッティングパラメータ1)
# wc: カットオフ角周波数 (フィッティングパラメータ2)

Vi = 10.0   # 初期推定値 (実験の入力電圧)
wc = 2000.0 # 初期推定値 (グラフが折れ曲がる付近のomega)

# 理論式: Vo = Vi * (w/wc) / sqrt(1 + (w/wc)^2)
f(x) = Vi * (x/wc) / sqrt(1 + (x/wc)**2)

# 4. フィッティング実行 (2列目:omega, 3列目:Vo を使用)
# 対数軸(logscale)ではなく、線形スケールでfitを実行します
fit f(x) DATAFILE using 2:3 via Vi, wc

# 5. 結果の計算 (使用した抵抗 R = 51kΩ)
R = 51000.0
# カットオフ周波数の関係式 wc = 1/CR より、C = 1/(wc*R)
C_calc = 1.0 / (wc * R)

# 6. 結果を画面に出力
print "========================================="
print " Fitting Results (解析結果)"
print "========================================="
print sprintf(" Fitted Input Voltage (Vi) = %.4f V", Vi)
print sprintf(" Cutoff Angular Freq (wc)  = %.4f rad/s", wc)
print sprintf(" Resistance (R)            = %.1f Ohm", R)
print "-----------------------------------------"
print sprintf(" Calculated Capacitance (C)= %.4e F", C_calc)
print sprintf("                           = %.2f nF", C_calc * 1e9)
print "========================================="

# 7. グラフ描画 (テキストに従い両対数グラフ)
set logscale xy
set grid mxtics mytics
set title "CR High-Pass Filter Frequency Response"
set xlabel "Angular Frequency [rad/s]"
set ylabel "Output Voltage [V]"
set key bottom right

# データ範囲設定 (必要に応じて調整してください)
set xrange [50:1000000] 
set yrange [0.1:15]

# プロット実行
# points: 実験データ, lines: フィッティング曲線
plot DATAFILE using 2:3 title "Measured Data" pointtype 7 pointsize 1.5, \
     f(x) title sprintf("Fit Curve (wc=%.1f)", wc) lw 2 linecolor rgb "red"