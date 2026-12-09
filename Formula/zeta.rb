class Zeta < Formula
  desc "Header-only general purpose library"
  homepage "https://github.com/redcode/Zeta"
  url "https://zeta.st/download/Zeta-0.1-pre-2026-12-09.tar.xz"
  version "0.1-pre-2026-12-09"
  sha256 "21d565dfdd54d61f84760769d8dd58ec60f363675c0f889284765953aab7db5e"
  license "LGPL-3.0-or-later"

  depends_on "cmake" => :build

  def install
    args = %w[
      -DZeta_WITH_CMAKE_SUPPORT=YES
      -DZeta_WITH_HTML_DOCUMENTATION=NO
      -DZeta_WITH_PDF_DOCUMENTATION=NO
      -DZeta_WITH_PKGCONFIG_SUPPORT=YES
      -DZeta_WITH_STANDARD_DOCUMENTS=NO
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build", "--strip"
  end

  test do
    (testpath/"test.c").write <<~EOS
      #include <Z/version.h>
      #include <Z/macros/language.h>
      #include <stdio.h>
      int main(int argc, char **argv)
        {
        Z_UNUSED(argc) Z_UNUSED(argv)
        puts(Z_LIBRARY_VERSION == Z_VERSION(Z_LIBRARY_VERSION_MAJOR, Z_LIBRARY_VERSION_MINOR, Z_LIBRARY_VERSION_MICRO) ? "passed" : "failed");
        return 0;
        }
    EOS

    (testpath/"CMakeLists.txt").write <<~EOS
      cmake_minimum_required(VERSION 3.3...${CMAKE_VERSION})
      project(test LANGUAGES C)
      find_package(Zeta REQUIRED)
      add_executable(test "${CMAKE_CURRENT_SOURCE_DIR}/test.c")
      target_link_libraries(test PRIVATE Zeta)
    EOS

    system "cmake", "-S", testpath, "-B", (testpath/"build"), *std_cmake_args
    system "cmake", "--build", (testpath/"build")
    assert_equal "passed", shell_output(testpath/"build"/"test").strip
  end
end
