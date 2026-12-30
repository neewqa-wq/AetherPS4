# สร้าง iOS ด้วย Windows และ GitHub Actions

Workflow อยู่ที่ `.github/workflows/ios-build.yml` ใช้ macOS runner และ Xcode
หากสร้างสำเร็จจะมีไฟล์ IPA แบบยังไม่ลงนามใน Artifacts พร้อมบันทึกการสร้าง

## สถานะสำคัญ

กู้ `CMakeLists.txt` หลักจาก commit `74f94b6` ของต้นทางแล้ว
Workflow เรียก `runtime/scripts/build-ios-core.sh` เพื่อสร้างไลบรารีแกน
ก่อนสร้างแอปด้วย Xcode ขั้นตอนนี้ยังไม่ได้รับการทดสอบบน macOS
หากล้มเหลวให้ดู Artifacts ชื่อ core-build-log หรือ ios-build-log
การคอมไพล์แกนและความเข้ากันได้ของกราฟิกยังต้องตรวจสอบบนเครื่องจริง

## ใช้งานจาก Windows

1. Fork โครงการ AetherPS4 บน GitHub ไปยังบัญชีของคุณ
2. เปิด PowerShell ในโฟลเดอร์ AetherPS4 สร้าง branch ด้วย
   `git switch -c ios-actions`
3. บันทึกการเปลี่ยนแปลงด้วย
   `git add .github/workflows/ios-build.yml docs-ios-actions-th.md AetherPS4-iOS CMakeLists.txt externals/CMakeLists.txt runtime/scripts/build-ios-core.sh`
   แล้วใช้ `git commit -m "Add iOS build workflow and portable Xcode paths"`
4. เพิ่มปลายทาง fork ด้วย `git remote add myfork https://github.com/USERNAME/AetherPS4.git`
   โดยแทน USERNAME ด้วยชื่อบัญชี แล้วใช้ `git push -u myfork ios-actions`
5. บน GitHub เปิด Actions เพื่อดูรอบที่เริ่มจากการ push
   การใช้ Run workflow ต้องมีไฟล์ workflow อยู่บน default branch ด้วย
   เมื่อรันเสร็จดู log และ Artifacts ของรอบนั้น

ต้องแก้ระบบสร้างแกนก่อนจึงจะได้ IPA ที่สมบูรณ์ ส่วน IPA ที่ workflow จัดแพ็ก
ยังไม่ลงนามและต้องผ่านกระบวนการลงนามที่ Apple รองรับก่อนติดตั้ง
ค่าใช้จ่ายและโควตาของ macOS runner ขึ้นกับแผน GitHub ของบัญชี
