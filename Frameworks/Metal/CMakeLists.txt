cmake_minimum_required(VERSION 3.25)
project(DarwinMetal LANGUAGES Swift)
include(CTest)

set(TKP_ROOT "$ENV{TKP_ROOT}" CACHE PATH "TunkiPlatform source checkout")
set(TKP_LIB "$ENV{TKP_LIB}" CACHE PATH "Directory containing libTunkiPlatform.dylib")
find_path(TKP_INCLUDE_DIR TKPMetal.h HINTS "${TKP_ROOT}/include" REQUIRED)
find_library(TKP_LIBRARY TunkiPlatform HINTS "${TKP_LIB}" REQUIRED)
add_library(Metal SHARED Sources/Metal.swift Sources/Commands.swift Sources/Render.swift)
# The Ninja generator leaves Swift on the host architecture when only
# CMAKE_OSX_ARCHITECTURES is set. Pass the same triple to the client test.
set(_triple "${CMAKE_Swift_COMPILER_TARGET}")
if(CMAKE_OSX_ARCHITECTURES AND NOT _triple)
  list(LENGTH CMAKE_OSX_ARCHITECTURES _count)
  if(NOT _count EQUAL 1)
    message(FATAL_ERROR "Use a separate build directory for each Swift architecture")
  endif()
  set(_minimum "${CMAKE_OSX_DEPLOYMENT_TARGET}")
  if(NOT _minimum)
    set(_minimum "13.0")
  endif()
  set(_triple "${CMAKE_OSX_ARCHITECTURES}-apple-macosx${_minimum}")
endif()
if(_triple)
  target_compile_options(Metal PRIVATE -target "${_triple}")
endif()
target_include_directories(Metal PRIVATE "${TKP_INCLUDE_DIR}")
target_link_libraries(Metal PRIVATE "${TKP_LIBRARY}")
target_link_options(Metal PRIVATE -Xlinker -not_for_dyld_shared_cache)
set_target_properties(Metal PROPERTIES
  FRAMEWORK TRUE FRAMEWORK_VERSION A
  MACOSX_FRAMEWORK_IDENTIFIER org.tunki.Metal
  INSTALL_NAME_DIR /System/Library/Frameworks
  BUILD_WITH_INSTALL_NAME_DIR TRUE
  Swift_LANGUAGE_VERSION 5)
# Ninja writes the Swift dependency manifest alongside the Mach-O image.
# Keep build-time absolute paths out of the installed bundle.
install(DIRECTORY "$<TARGET_BUNDLE_DIR:Metal>" DESTINATION System/Library/Frameworks
        USE_SOURCE_PERMISSIONS PATTERN "*.d" EXCLUDE)
if(BUILD_TESTING)
  add_test(NAME MetalObjectiveC COMMAND "${CMAKE_COMMAND}" -E env
    "METAL_TEST_TARGET=${_triple}" "TKP_ROOT=${TKP_ROOT}" "${CMAKE_CURRENT_SOURCE_DIR}/Tests/run.sh")
endif()
