# Flutter's Linux build integration. Generated ephemeral files are created by flutter run/build.
set(EPHEMERAL_DIR "${CMAKE_CURRENT_SOURCE_DIR}/ephemeral")
include(${EPHEMERAL_DIR}/generated_config.cmake)

set(WRAPPER_ROOT "${EPHEMERAL_DIR}/cpp_client_wrapper")
add_subdirectory(${WRAPPER_ROOT} flutter)
add_subdirectory("plugins")
