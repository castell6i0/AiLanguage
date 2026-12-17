# Theo stack

Đọc đúng mục của stack đang làm. Kiểm tra phiên bản dự án khai báo trước khi dùng.

| Stack | Phiên bản khai báo ở | Có sẵn, đừng tự viết | Bẫy khi viết ngắn | Kiểm chứng |
|---|---|---|---|---|
| Python | `pyproject.toml` | `itertools.batched` (3.12+), `Counter`, `functools.cache`, `pathlib`, `dataclass` | `groupby` chỉ gộp phần tử liền kề; default mutable; `cache` trên method giữ object sống; `assert` mất khi chạy `-O` | `ruff check`, `pytest` |
| JS/TS | `package.json`, `tsconfig.json` | `Object.groupBy`, `structuredClone`, `URLSearchParams`, `Intl`, `AbortSignal.timeout` | `\|\|` nuốt `0` và `""` (dùng `??`); `sort()` mặc định so chuỗi; `forEach` không chờ `async`; `JSON` làm mất `Date` | `tsc --noEmit`, lint, test |
| C#/.NET | `TargetFramework` trong `*.csproj` / `Directory.Build.props` | LINQ, `record`, DataAnnotations, EF constraint | `CountBy`, `AggregateBy` chỉ có từ .NET 9; liệt kê `IEnumerable` hai lần; N+1 query; `async void`; `DateTime.Now` thay vì UTC | `dotnet build`, `dotnet test` |
| Dart/Flutter | `pubspec.yaml` (`environment`) | records, `switch` expression, `firstOrNull` (`dart:core` từ 3.0) | `!` trên null; dùng `BuildContext` sau `await` mà không kiểm tra `mounted`; quên `dispose` controller | `flutter analyze`, `flutter test` |
| Rust | `Cargo.toml` (`edition`, `rust-version`) | iterator, `?`, `derive`, `let else` | `unwrap()` ngoài test; `clone()` để né borrow; `as` cắt số | `cargo clippy`, `cargo test` |
| Java | `pom.xml` / `build.gradle` | `record`, Stream, `switch` expression | `Collectors.toMap` ném lỗi khi trùng key; `==` trên object; `Stream.toList()` không sửa được | test của dự án |
| C++ | `CMakeLists.txt` (`CMAKE_CXX_STANDARD`) | `<algorithm>`, RAII, smart pointer | tham chiếu treo từ `string_view`/lambda; iterator bị vô hiệu; trừ số unsigned | build với `-Wall -Wextra`, sanitizer |
| Unity | `ProjectSettings/ProjectVersion.txt` | Input System, ScriptableObject | `?.` và `??` bỏ qua kiểm tra null của `UnityEngine.Object`; cấp phát trong `Update` | Test Runner |
