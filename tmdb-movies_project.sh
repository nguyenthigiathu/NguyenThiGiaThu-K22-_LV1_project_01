#!/bin/bash

echo "BẮT ĐẦU CHẠY DỮ LIỆU TMDB-MOVIES PROJECT"

# Tạo thư mục output
mkdir -p output

# Kiểm tra file csv đã có chưa, nếu chưa thì tải về:
if [ ! -f tmdb-movies.csv ]; then
echo "Chưa có file CSV, đang tải dữ liệu về hệ thống"
wget -q https://raw.githubusercontent.com/yinghaoz1/tmdb-movie-dataset-analysis/master/tmdb-movies.csv -O tmdb-movies.csv
fi

# 1. Sắp xếp các bộ phim theo ngày phát hành giảm dần
echo "1. Sắp xếp các bộ phim theo ngày phát hành giảm dần\
output/movies_sorted_by_date_desc.csv"
(head -1 tmdb-movies.csv && tail -n +2 tmdb-movies.csv | sort -t',' -k16,16r) > output/movies_sorted_by_date_desc.csv

# 2. Lọc ra các bộ phim có đánh giá trung bình trên 7.5
echo "2. Lọc ra các bộ phim có đánh giá trung bình trên 7.5"
awk -F',' 'NR==1 || $18>7.5' tmdb-movies.csv > output/movies_vote_above_75.csv

# 3. Tìm ra phim nào có doanh thu cao nhất và doanh thu thấp nhất
echo "3. Tìm ra phim nào có doanh thu cao nhất và doanh thu thấp nhất"
# Lệnh sắp xếp theo cột 5 (doanh thu) và lấy phim có doanh thu cao nhất
tail -n +2 tmdb-movies.csv | sort -t',' -k5,5nr | head -1 > output/highest_revenue.txt
# Lệnh lấy phim có doanh thu thấp nhất
tail -n +2 tmdb-movies.csv | sort -t',' -k5,5n | head -1 > output/lowest_revenue.txt

# 4. Tính tổng doanh thu của tất cả các bộ phim
echo "4. Tính tổng doanh thu tất cả các bộ phim"
awk -F',' 'NR>1 {sum+=$5} END {print sum}' tmdb-movies.csv > output/total_revenue.txt

# 5. Top 10 bộ phim đem về lợi nhuận cao nhất
echo "5. Top 10 bộ phim đem về lợi nhuận cao nhất"
awk -F',' 'NR==1 {print "title,profit"; next} {profit=$5-$4; print $6","profit}' tmdb-movies.csv | sort -t',' -k2,2nr | head -10 > output/top_10_profit_movies.csv

# 6. Tìm đạo diễn có nhiều phim nhất
echo "6.1. Đạo diễn nào có nhiều bộ phim nhất"
awk -F',' 'NR>1 && $9!="" {print $9}' tmdb-movies.csv | sort | uniq -c | sort -nr > output/director_movie_count.txt

echo "6.2. Tìm diễn viên có nhiều phim nhất"
awk -F',' 'NR>1 && $7!="" {print $7}' tmdb-movies.csv | tr '|' '\n' | sort | uniq -c | sort -nr > output/actor_movie_count.txt

# 7. Thống kê số lượng phim theo các thể loại.
echo "7. Thống kê số lượng phim theo các thể loại."
awk -F',' 'NR>1 && $14!="" {print $14}' tmdb-movies.csv | tr '|' '\n' | sort | uniq -c | sort -nr > output/movie_count_by_genre.txt

# 8. Kiểm tra phim báo lỗ (doanh thu nhỏ hơn ngân sách)
echo "8.Kiểm tra phim báo lỗ (doanh thu nhỏ hơn ngân sách)
awk -F',' 'NR>1 && $5<$4 {print $6}' tmdb-movies.csv > output/loss_movies.txt

# In ra thông báo kết thúc phân tích
echo "HOÀN THÀNH"
echo "Kết quả đã được lưu trong thư mục ./output/"
