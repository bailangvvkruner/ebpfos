# Keep failed transport output for diagnosis. Only a complete download can
# replace the named input; retries never remove or truncate that input.
function(ebpfos_download url output)
  get_filename_component(parent "${output}" DIRECTORY)
  file(MAKE_DIRECTORY "${parent}")
  set(sequence 0)
  foreach(attempt RANGE 0 5)
    while(EXISTS "${output}.download-${sequence}" OR
          EXISTS "${output}.download-${sequence}.status")
      math(EXPR sequence "${sequence} + 1")
    endwhile()
    set(pending "${output}.download-${sequence}")
    file(DOWNLOAD "${url}" "${pending}" STATUS status)
    file(WRITE "${pending}.status" "${status}\n")
    list(GET status 0 error)
    if(NOT error)
      file(RENAME "${pending}" "${output}")
      return()
    endif()
    # 6/7/8/15/28 are the transport failures CMake names directly; 22 is "HTTP
    # response code said error", which a CDN emits for transient 5xx and for a
    # real 404 alike. Retrying it costs one round trip and removes the flake;
    # a permanent error still fails here, with the URL and CMake's own status.
    if(NOT error MATCHES "^(6|7|8|15|22|28)$" OR attempt EQUAL 5)
      message(FATAL_ERROR "Cannot fetch ${url}: ${status}; retained ${pending}")
    endif()
    message(STATUS "Retry ${url}: ${status}; retained ${pending}")
  endforeach()
endfunction()
