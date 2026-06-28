# TrainingDemo - GUI/API Automation Testing

Project automation test bằng Java Maven cho 2 nhóm hệ thống:

- **BlazeDemo**: kiểm thử luồng tìm chuyến bay, chọn chuyến bay và đặt vé trên `https://blazedemo.com/`.
- **YoEdu Management**: kiểm thử web UI và một phần API của hệ thống quản lý giáo dục YoEdu, trọng tâm là module **Quản lý học viên**.

Framework chính:

- Java 17
- Maven
- Selenium WebDriver
- Cucumber
- TestNG
- RestAssured
- WebDriverManager
- Maven Cucumber Reporting
- Excel report bằng PowerShell COM automation

## Trạng thái hiện tại

Luồng mặc định đã được chỉnh theo hướng an toàn:

- `mvn test` chỉ chạy `@blazedemo`.
- YoEdu UI `@hocvien` phải chạy riêng vì có tạo dữ liệu học viên và export Excel.
- YoEdu API `@yoeduapi` phải chạy riêng và file batch có bước xác nhận vì có update/delete dữ liệu thật.
- Screenshot được attach vào Cucumber report và lưu ra `target/screenshots`.
- BlazeDemo và YoEdu có script tự ghi kết quả vào Excel sau khi chạy.
- Nếu case FAIL, script Excel sẽ tạo/cập nhật bug tự động trong sheet `Bugs` với mã `AUTO_<TestCaseID>`.

## Cấu Trúc Project

```text
TrainingDemo/
  pom.xml
  testng.xml
  README.md
  .gitignore

  run_tests.bat
  run_blazedemo.bat
  run_blazedemo_auto.bat
  run_yoedu_hocvien.bat
  run_yoedu_hocvien_auto.bat
  run_yoedu_api.bat
  run_yoedu_api_auto.bat

  dry_run_blazedemo.bat
  dry_run_yoedu_hocvien.bat
  dry_run_yoedu_api.bat

  scripts/
    update_blazedemo_excel_results.ps1
    update_yoedu_excel_results.ps1

  src/main/resources/
    application.properties
    data.properties
    errorMessage.properties
    apiURL.json

  src/test/resources/feature/
    BlazeDemoFindFlight.feature
    ManagementYoEdu.feature
    API_RestAssured.feature

  src/test/java/common/
    RunParallel.java
    ContextSteps.java
    CommonSteps.java
    CommonFunctions.java
    ThreadWebDriver.java

  src/test/java/stepsDefinition/
    BlazeDemoManagementSteps.java
    ManagementEduSteps.java
    APITesting.java

  src/test/java/pageObject/
    blazeDemoSelect.java
    blazeDemoChoose.java
    blazeDemoPurchase.java
    blazeDemoConfirmation.java
    managementEduLogin.java
    managementEduDashboard.java
    managementEduHocVien.java
    managementEduThemHocVien.java
    managementEduPhongHoc.java

  Bao_Cao_Test_BlazeDemo.xlsx
  Bao_Cao_Test_Hoc_Vien.xlsx
```

## Cấu Hình

File chính: `src/main/resources/application.properties`

```properties
browserName=chrome
headless=false
screenshotMode=always
downloadDirectory=downloads
osName=Windows
objectTimeout=60
timeSleep=3000

baseUrl=https://blazedemo.com/
yoeduBaseUrl=https://management.yoedu.vn/
yoeduApiUrl=https://apigateway.yoot.vn/
```

Ý nghĩa cấu hình quan trọng:

- `browserName`: browser đang dùng, hiện hỗ trợ chính là `chrome`.
- `headless`: đặt `true` nếu muốn chạy Chrome headless.
- `screenshotMode`:
  - `always`: chụp ảnh sau mọi scenario.
  - `fail`: chỉ chụp khi scenario fail.
  - `disabled`: tắt screenshot.
- `downloadDirectory`: thư mục download trong project, mặc định là `downloads`.
- `objectTimeout`: timeout tìm element.
- `baseUrl`: URL BlazeDemo.
- `yoeduBaseUrl`, `yoeduApiUrl`: URL YoEdu.

Lưu ý bảo mật: file `application.properties` hiện có cấu hình môi trường và secret/API credential. Khi đưa source lên GitHub hoặc gửi cho người khác, nên chuyển secret sang biến môi trường hoặc file local không commit.

## Cách Chạy Nhanh

Mở terminal tại thư mục project:

```bat
cd /d E:\TrainingDemo
```

Compile không chạy scenario:

```bat
mvn -q test-compile
```

Chạy mặc định an toàn, hiện chỉ chạy BlazeDemo:

```bat
mvn test
```

Chạy BlazeDemo và tự cập nhật Excel:

```bat
run_blazedemo_auto.bat
```

Chạy YoEdu học viên và tự cập nhật Excel:

```bat
run_yoedu_hocvien_auto.bat
```

Chạy YoEdu API và tự cập nhật Excel:

```bat
run_yoedu_api_auto.bat
```

YoEdu API có prompt xác nhận vì có thao tác update/delete dữ liệu thật.

## Dry Run

Dry run chỉ kiểm tra Gherkin step có map đủ sang Java step definition hay không. Dry run không thao tác browser/API thật.

```bat
dry_run_blazedemo.bat
dry_run_yoedu_hocvien.bat
dry_run_yoedu_api.bat
```

Hoặc chạy trực tiếp:

```bat
mvn test -Dcucumber.filter.tags="@blazedemo" -Dcucumber.execution.dry-run=true
mvn test -Dcucumber.filter.tags="@hocvien" -Dcucumber.execution.dry-run=true
mvn test -Dcucumber.filter.tags="@yoeduapi" -Dcucumber.execution.dry-run=true
```

## Tag Test

Tag chính:

- `@blazedemo`: toàn bộ luồng BlazeDemo.
- `@purchase`: các case đặt vé BlazeDemo.
- `@hocvien`: module học viên YoEdu UI.
- `@YoEdulogin`: login YoEdu UI.
- `@yoeduapi`: API YoEdu.
- `@excel`: export Excel từ YoEdu UI.

Ví dụ:

```bat
mvn test -Dcucumber.filter.tags="@blazedemo"
mvn test -Dcucumber.filter.tags="@hocvien"
mvn test -Dcucumber.filter.tags="@YoEdulogin"
mvn test -Dcucumber.filter.tags="@yoeduapi"
```

## Report Và Evidence

Sau khi chạy test, report nằm ở:

```text
target/cucumber/index.html
target/cucumber.json
target/cucumber.xml
target/cucumber-html-reports/
target/screenshots/
```

Screenshot:

- Được chụp trong `@After` hook của `ContextSteps`.
- Được attach vào Cucumber report với tên dạng `PASS screenshot - <Scenario name>` hoặc `FAIL screenshot - <Scenario name>`.
- Được lưu thành file PNG trong `target/screenshots`.
- Tên file có status, scenario name và timestamp.

Download:

- Chrome được cấu hình tải file về `downloads/`.
- Test export Excel của YoEdu kiểm tra file `.xlsx` trong thư mục này.

## Excel Report

Project có 2 workbook chính:

```text
Bao_Cao_Test_BlazeDemo.xlsx
Bao_Cao_Test_Hoc_Vien.xlsx
```

Các sheet quan trọng:

- `Auto Test Cases`: danh sách test case automation.
- `Traceability`: mapping giữa test case, feature, step definition và page object.
- `Bugs`: danh sách bug/ghi chú lỗi.

Script cập nhật kết quả:

```text
scripts/update_blazedemo_excel_results.ps1
scripts/update_yoedu_excel_results.ps1
```

Các script đọc `target/cucumber.json` rồi ghi vào workbook:

- `Automation Status`
- `Actual Result`
- `Last Run Time`
- `Evidence`

Nếu case FAIL:

- Script tạo hoặc cập nhật dòng bug trong sheet `Bugs`.
- Mã bug tự động có dạng `AUTO_<TestCaseID>`.
- Bug ghi actual result, evidence và thời gian chạy.

Chạy script thủ công:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\update_blazedemo_excel_results.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\update_yoedu_excel_results.ps1
```

Lưu ý: PowerShell script dùng Excel COM automation nên máy chạy cần có Microsoft Excel.

## Luồng BlazeDemo

Feature: `src/test/resources/feature/BlazeDemoFindFlight.feature`

Các case chính:

- Mở trang BlazeDemo.
- Tìm chuyến bay Boston -> London.
- Tìm chuyến bay Philadelphia -> Rome.
- Chọn chuyến bay và vào trang purchase.
- Điền thông tin đặt vé.
- Verify trang confirmation.
- Verify confirmation table có booking id, status, amount, card number và expiration.

Chạy:

```bat
run_blazedemo_auto.bat
```

Kết quả sẽ được ghi vào:

```text
Bao_Cao_Test_BlazeDemo.xlsx
```

## Luồng YoEdu Học Viên

Feature: `src/test/resources/feature/ManagementYoEdu.feature`

Các nhóm case:

- Login valid/invalid.
- Điều hướng đến danh sách học viên.
- Tìm kiếm học viên hợp lệ/không hợp lệ.
- Advanced search theo số điện thoại người giới thiệu.
- Tạo mới học viên.
- Validate required fields.
- Hủy form không lưu.
- Reload clear search box.
- Export Excel có dữ liệu.
- Export Excel rỗng khi search không ra kết quả.

Chạy:

```bat
run_yoedu_hocvien_auto.bat
```

Kết quả sẽ được ghi vào:

```text
Bao_Cao_Test_Hoc_Vien.xlsx
```

Cảnh báo: nhóm `@hocvien` đang chạy trên môi trường thật và có scenario tạo dữ liệu học viên. Chỉ chạy khi môi trường/dữ liệu test phù hợp.

## Luồng YoEdu API

Feature: `src/test/resources/feature/API_RestAssured.feature`

Các nhóm case:

- Login lấy access token YoEdu.
- Update/delete classroom.
- Delete student.
- Negative case với ID không tồn tại.

Chạy:

```bat
run_yoedu_api_auto.bat
```

Cảnh báo: nhóm `@yoeduapi` có update/delete dữ liệu thật. File batch sẽ yêu cầu nhập `YES` trước khi chạy.

## Quy Ước Khi Thêm Test

Khi thêm scenario mới:

1. Thêm Gherkin scenario vào file `.feature`.
2. Gắn tag phù hợp, ví dụ `@blazedemo`, `@hocvien`, `@yoeduapi`.
3. Thêm step definition trong `src/test/java/stepsDefinition`.
4. Đặt logic thao tác UI trong Page Object.
5. Assertion phải kiểm tra expected result thật, tránh chỉ kiểm tra element tồn tại nếu chưa đủ ý nghĩa.
6. Nếu muốn ghi vào Excel, thêm test case ID vào workbook và cập nhật mapping line trong script tương ứng.

## Nguyên Tắc Chất Lượng

Nên ưu tiên:

- Dùng explicit wait thay cho `Thread.sleep`.
- Dùng data test random có kiểm soát để tránh trùng dữ liệu.
- Không hard-code credential/secret trong feature hoặc Java.
- Không dùng ID thật cho update/delete API nếu chưa có seed/cleanup dữ liệu riêng.
- Không chạy destructive API trong default test.
- Đọc report Cucumber và Excel sau mỗi lần chạy.

## Known Issues

- Selenium hiện đang là `4.8.3`, trong khi máy chạy đang dùng Chrome/ChromeDriver mới hơn nhiều. Test vẫn pass, nhưng log có warning CDP version mismatch. Nên nâng Selenium/WebDriverManager theo bộ version tương thích trước khi đưa vào CI dài hạn.
- Một số feature/source cũ đang có dấu hiệu lỗi encoding tiếng Việt trong console/output. Nên thống nhất toàn bộ source về UTF-8 và cấu hình IDE/Maven/terminal cùng encoding.
- YoEdu UI/API đang trỏ môi trường thật và dùng credential hard-code. Đây là rủi ro bảo mật và dữ liệu, nên chuyển sang biến môi trường hoặc secret manager nếu dùng lâu dài.
- Một số Page Object còn dùng `Thread.sleep`. Nên thay dần bằng explicit wait theo trạng thái UI cụ thể.

## File Sinh Ra Khi Chạy

Các file/thư mục sinh ra sau khi chạy test:

```text
target/
downloads/
*.log
```

Các file này đã được đưa vào `.gitignore`.

## Kiểm Tra Gần Nhất

Các lệnh nên chạy trước khi nộp source:

```bat
mvn -q test-compile
mvn test -Dcucumber.filter.tags="@blazedemo"
mvn test -Dcucumber.filter.tags="@hocvien" -Dcucumber.execution.dry-run=true
mvn test -Dcucumber.filter.tags="@yoeduapi" -Dcucumber.execution.dry-run=true
```

Không nên chạy thật `@hocvien` hoặc `@yoeduapi` trên môi trường chung nếu chưa xác nhận dữ liệu test.
