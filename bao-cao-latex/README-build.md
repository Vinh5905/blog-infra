# Báo cáo BlogApp · Nhóm 11 · NT548.R11

- [Báo cáo PDF](main.pdf) và [mã nguồn LaTeX](main.tex)
- [Bản trình chiếu HTML](BlogApp.html) — chọn **Download raw file** trên GitHub rồi mở bằng trình duyệt.
- [Mục lục ảnh minh chứng](minh-chung/index.md) và [checklist](CHECKLIST-MINH-CHUNG.md). Ảnh dùng trong báo cáo nằm tại `graphics/evidence/`. Các ảnh bổ sung được nhóm trong `minh-chung/`.

## Biên dịch báo cáo

Yêu cầu: Tectonic (`brew install tectonic`). Không cần TeX Live, pdflatex hay biber.

```bash
cd bao-cao-latex
tectonic -X compile --keep-logs main.tex   # ra main.pdf, main.log, main.blg
```

Lần đầu Tectonic tải gói và font từ bundle (vài phút); các lần sau dùng cache.

## Khác biệt so với template SVUIT gốc

- **Engine XeTeX** (Tectonic). `project.cls` bỏ `mathptmx` + `fontenc T5`, dùng `fontspec`:
  chữ chính TeX Gyre Termes (giống Times, đủ dấu tiếng Việt), chữ đơn cách Latin Modern Mono.
  `main.tex` bỏ `\usepackage[utf8]{vietnam}`, `lipsum`, `blindtext`, `subfiles`.
- **babel**: tiếng Việt là ngôn ngữ chính (`[english,vietnamese]`) → "Mục lục", "Danh sách hình vẽ", "Hình", "Bảng".
- **Tài liệu tham khảo**: `biblatex` với `backend=bibtex` (Tectonic tự chạy bibtex nội bộ), `style=numeric`,
  `sorting=none` (theo thứ tự trích dẫn). Không dùng biber vì biber của Homebrew không khớp biblatex 3.17
  trong bundle Tectonic. biblatex chưa có tệp ngôn ngữ tiếng Việt nên ánh xạ sang english
  và Việt hóa chuỗi "truy cập ngày". Nguồn: `refs/a.bib`, `refs/b.bib`, `refs/c.bib`
  (chỉ mục được trích dẫn mới in ra). `ref.bib` là tệp mẫu của template, không dùng.
- Hình/bảng đánh số theo chương (1.1, 2.3…). Thêm `float`, `rotating`, `xurl`, `csquotes`, `array`.
- Chương được chèn bằng `\inputifexists{...}` (bỏ qua file chưa có).
- Hình tổng quan (Hình 2.1) đặt trên trang xoay ngang (`sidewaysfigure`) để chữ trong sơ đồ dễ đọc.

## Cảnh báo còn lại (không ảnh hưởng nội dung)

- `There were undefined references` / `Please (re)run BibTeX` ở lượt cuối: do biblatex dùng bibtex
  backend; PDF không còn `[?]` hay `??`.
- `No hyphenation patterns ... Vietnamese`: tiếng Việt không cần ngắt âm tiết.
