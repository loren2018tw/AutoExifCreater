#!/bin/bash
# 這個腳本會掃描目前目錄及其所有子目錄中的影像檔。
# 如果影像檔沒有 EXIF 拍攝日期資訊 (DateTimeOriginal)，
# 它會嘗試從影像檔的上層目錄名稱中提取日期 (例如：20020501_相簿名稱)，
# 並將提取的日期寫入影像檔的 EXIF 拍攝日期中。

# --- 必要條件 ---
# 1. 確保您的系統已安裝 exiftool。參考 exiftool 官方網站： https://exiftool.org/


# 遞迴函數，用於遍歷目錄
list_recursive() {
    local dir="$1"
    local dir_basename="$(basename "$dir")"
    # local date_time_original
    local extracted_ymd=""
    local new_date=""
    
    # 檢查目錄是否存在且可讀
    if [[ ! -d "$dir" ]]; then
        echo "錯誤: 目錄 '$dir' 不存在或無法存取。"
        return 1
    fi

    # 使用正則表達式匹配以 8 位數字開頭的字串
    if [[ "$dir_basename" =~ ^([0-9]{8}) ]]; then
        extracted_ymd="${BASH_REMATCH[1]}"
        echo "處理目錄: '$dir_basename'，提取的日期為: $extracted_ymd"
        new_date="${extracted_ymd:0:4}:${extracted_ymd:4:2}:${extracted_ymd:6:2} 00:00:00"
    else
        extracted_ymd="" # 如果不匹配則返回空字串
        echo "警告: 目錄 '$dir' 不符合日期格式 (YYYYMMDD)。"
    fi


    # 進入指定目錄
    # 使用 'shopt -s nullglob' 處理沒有檔案時的迴圈錯誤
    # for item in "$dir"/*; 這樣寫會在目錄為空時出現問題，因此用下面這種寫法
    for item in "$dir"/* "$dir"/.[!.]* "$dir"/..?*; do
        # 檢查是否存在任何匹配項目，如果沒有則跳過
        if [[ ! -e "$item" ]]; then
            continue
        fi

        # 檢查是否為目錄
        if [[ -d "$item" ]]; then
            # 排除掉 '.' 和 '..'
            if [[ "$(basename "$item")" != "." && "$(basename "$item")" != ".." ]]; then
                echo "$item"
                # 遞迴呼叫自身，處理子目錄
                list_recursive "$item"
            fi
        # 檢查是否為檔案，且上層目錄有提取到日期
        elif [[ -f "$item" && -n "$extracted_ymd" ]]; then
            # 判斷副檔名是否為圖片檔
            case "$item" in
                *.jpg|*.jpeg|*.png|*.gif|*.bmp)
                    echo "$item"
                    current_date=$(exiftool -s3 -d %Y:%m:%d\ %H:%M:%S -DateTimeOriginal "$item" 2>/dev/null)
                    
                    if [ -z "$current_date" ]; then
                        if [ "$run_flag" = true ]; then
                            # 如果沒有找到拍攝日期，則寫入提取的日期
                            echo "  - 將寫入 EXIF 拍攝日期 (DateTimeOriginal): $new_date"
                            exiftool -overwrite_original -DateTimeOriginal="$new_date" "$item"
                        else
                            echo "  - 模擬寫入 EXIF 拍攝日期 (DateTimeOriginal): $new_date"
                        fi  
                    else
                        echo "  - EXIF 拍攝日期 (DateTimeOriginal): $current_date"
                    fi    
                    ;;
                *)
                    # 非圖片檔則略過
                    ;;
            esac
        fi    
    done
}

# --- 函式：顯示使用說明 ---
usage() {
    echo "Usage: $0 [-d <directory_path>] [--run]"
    echo "  -d <directory_path>   指定要操作的目錄。如果未指定，則使用目前目錄。"
    echo "  --run                 執行寫入模式，無此參數將執行模擬模式。"
    exit 1
}


# 腳本主體
# 檢查 exiftool 是否存在 (確保每次迴圈都能發現問題)
if ! command -v exiftool &> /dev/null; then
    echo "錯誤：exiftool 未安裝。請先安裝 exiftool 後再執行此腳本。"
    exit 1
fi

# 檢查是否有傳入參數，若無則使用目前目錄
start_dir="."
run_flag=false

# --- 解析命令列參數 ---
# 當還有參數需要處理時，迴圈會繼續
while [[ $# -gt 0 ]]; do
    key="$1" # 將目前參數存到 key 變數中

    case $key in
        -d)
            # 檢查 -d 後面是否真的有提供路徑
            if [[ -n "$2" ]]; then
                start_dir="$2"
                shift # 消掉 -d
                shift # 消掉 <路徑>
            else
                echo "錯誤: -d 選項需要一個路徑參數。" >&2
                usage
            fi
            ;;
        --run)
            run_flag=true
            shift # 消掉 --run
            ;;
        -h|--help)
            usage
            ;;
        *)    # 處理未知的選項
            echo "錯誤: 未知的選項 '$1'" >&2
            usage
            ;;
    esac
done

echo "**************"
if [ "$run_flag" = true ]; then
    # 提示使用者
    read -p "這是寫入模式，是否要繼續執行？請按 y 繼續，按其他鍵結束: " user_input
    # 檢查使用者輸入是否為 y 或 Y
    if [[ "$user_input" == "y" || "$user_input" == "Y" ]]; then
        echo "將執行 exif 寫入模式..."
    else
        exit 1 # 結束腳本並返回非零狀態碼
    fi
else
    echo "未指定 --run 參數，將執行「模擬」模式，不會真正執行寫入 exif 動作。"
fi
echo "**************"
echo

echo "列出 '$start_dir' 目錄下的所有圖片檔案及子目錄..."
list_recursive "$start_dir"
echo "完成。"
