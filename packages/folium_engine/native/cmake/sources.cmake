# Pinned third-party sources. Every archive is verified by SHA-256.
# FOLIUM_SOURCE_CACHE lets several ABIs (and CI) share one unpacked copy.
if(NOT DEFINED FOLIUM_SOURCE_CACHE)
  set(FOLIUM_SOURCE_CACHE "${CMAKE_CURRENT_LIST_DIR}/../.sources")
endif()
file(TO_CMAKE_PATH "${FOLIUM_SOURCE_CACHE}" FOLIUM_SOURCE_CACHE)

function(folium_fetch name url sha256 dir out)
  set(root "${FOLIUM_SOURCE_CACHE}/${dir}")
  set(stamp "${FOLIUM_SOURCE_CACHE}/${dir}.${sha256}.ok")
  file(MAKE_DIRECTORY "${FOLIUM_SOURCE_CACHE}")
  # Parallel ABI builds must not unpack over one another.
  file(LOCK "${FOLIUM_SOURCE_CACHE}/fetch.lock" GUARD FUNCTION TIMEOUT 1200)
  if(NOT EXISTS "${stamp}")
    set(archive "${FOLIUM_SOURCE_CACHE}/${name}.tar.gz")
    message(STATUS "Folium: fetching ${name}")
    file(DOWNLOAD "${url}" "${archive}" EXPECTED_HASH SHA256=${sha256} TLS_VERIFY ON)
    file(REMOVE_RECURSE "${root}")
    file(ARCHIVE_EXTRACT INPUT "${archive}" DESTINATION "${FOLIUM_SOURCE_CACHE}")
    file(TOUCH "${stamp}")
  endif()
  set(${out} "${root}" PARENT_SCOPE)
endfunction()
