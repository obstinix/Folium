# Pinned third-party sources. Every archive is verified by SHA-256.
# RUBRIUM_SOURCE_CACHE lets several ABIs (and CI) share one unpacked copy.
if(NOT DEFINED RUBRIUM_SOURCE_CACHE)
  set(RUBRIUM_SOURCE_CACHE "${CMAKE_CURRENT_LIST_DIR}/../.sources")
endif()
file(TO_CMAKE_PATH "${RUBRIUM_SOURCE_CACHE}" RUBRIUM_SOURCE_CACHE)

function(rubrium_fetch name url sha256 dir out)
  set(root "${RUBRIUM_SOURCE_CACHE}/${dir}")
  set(stamp "${RUBRIUM_SOURCE_CACHE}/${dir}.${sha256}.ok")
  file(MAKE_DIRECTORY "${RUBRIUM_SOURCE_CACHE}")
  # Parallel ABI builds must not unpack over one another.
  file(LOCK "${RUBRIUM_SOURCE_CACHE}/fetch.lock" GUARD FUNCTION TIMEOUT 1200)
  if(NOT EXISTS "${stamp}")
    set(archive "${RUBRIUM_SOURCE_CACHE}/${name}.tar.gz")
    message(STATUS "Rubrium: fetching ${name}")
    file(DOWNLOAD "${url}" "${archive}" EXPECTED_HASH SHA256=${sha256} TLS_VERIFY ON)
    # The mark of an older package no longer describes what is in the folder.
    file(GLOB stale "${RUBRIUM_SOURCE_CACHE}/${dir}.*.ok")
    file(REMOVE ${stale} "${stamp}")
    file(REMOVE_RECURSE "${root}")
    file(ARCHIVE_EXTRACT INPUT "${archive}" DESTINATION "${RUBRIUM_SOURCE_CACHE}")
    file(TOUCH "${stamp}")
  endif()
  set(${out} "${root}" PARENT_SCOPE)
endfunction()
