
# AutoExifCreater

## 功能
- 這個腳本會掃描目前目錄及其所有子目錄中的影像檔。
- 如果影像檔沒有 EXIF 拍攝日期資訊 (DateTimeOriginal)，它會嘗試從影像檔的上層目錄名稱中提取日期 (例如：`20020501_相簿名稱`)，並將提取的日期寫入影像檔的 EXIF 拍攝日期中。

## 使用說明

`bash ./AutoExifCreater.sh [-d <directory_path>] [--run]`

- `-d <directory_path>`: 指定要操作的目錄。如果未指定，則使用目前目錄。
- `--run`: 執行寫入模式。無此參數將執行模擬模式，只顯示會執行的操作而不實際寫入。

---

# AutoExifCreater

## Features
- This script scans for image files in the current directory and all its subdirectories.
- If an image file lacks EXIF creation date information (`DateTimeOriginal`), it will attempt to extract the date from the parent directory's name (e.g., `20020501_AlbumName`) and write the extracted date into the image file's EXIF creation date.

## Usage

`bash ./AutoExifCreater.sh [-d <directory_path>] [--run]`

- `-d <directory_path>`: Specifies the directory to operate on. If not specified, the current directory will be used.
- `--run`: Executes in write mode. Without this parameter, the script will run in simulate mode, showing what actions it would take without actually writing any data.