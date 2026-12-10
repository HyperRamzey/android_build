#
# Copyright (C) 2015 The Android Open Source Project
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#

# We no longer provide a ccache prebuilt.
#
# Ours was old, and had a number of issues that triggered non-reproducible
# results and other failures. Newer ccache versions may fix some of those
# issues, but at the large scale of our build servers, we weren't seeing
# significant performance gains from using ccache -- you end up needing very
# good locality and/or very large caches if you're building many different
# configurations.
#
# Local no-change full rebuilds were showing better results, but why not just
# use incremental builds at that point?
#
# So if you still want to use ccache, continue setting USE_CCACHE, but also set
# the CCACHE_EXEC environment variable to the path to your ccache executable.
ifneq ($(CCACHE_EXEC),)
ifneq ($(filter-out false,$(USE_CCACHE)),)
  # The default check uses size and modification time, causing false misses
  # since the mtime depends when the repo was checked out
  CCACHE_COMPILERCHECK ?= content

  # See man page, optimizations to get more cache hits
  # implies that __DATE__ and __TIME__ are not critical for functionality.
  # Ignore include file modification time since it will depend on when
  # the repo was checked out
  #
  # LOCAL (Derp, 2026-12-10): this variable OVERRIDES sloppiness in the cache's
  # $CCACHE_DIR/ccache.conf (environment beats the config file in ccache 4), so
  # the shared-cache tuning in hm_mod/ccache.conf.canonical is dead unless it is
  # spelled here too. Added include_file_ctime (a repo sync recreates files and
  # moves ctime as well as mtime) and file_stat_matches(_ctime) (trust stat data
  # for unchanged headers instead of re-hashing every include on every compile;
  # false-hit risk only if content changes while size AND mtime stay identical).
  # Dropped file_macro: ccache removed it in 3.7.6 (4.x has no such option).
  CCACHE_SLOPPINESS := time_macros,include_file_mtime,include_file_ctime,file_stat_matches,file_stat_matches_ctime

  # Turn all preprocessor absolute paths into relative paths.
  # Fixes absolute paths in preprocessed source due to use of -g.
  # We don't really use system headers much so the rootdir is
  # fine; ensures these paths are relative for all Android trees
  # on a workstation.
  CCACHE_BASEDIR := /

  # LOCAL (Derp, 2026-12-10): CCACHE_CPP2 was removed in ccache 4.12 (the
  # run_second_cpp option no longer exists); it was ignored here and is dropped
  # so the build environment matches what ccache actually reads.

  ifndef CC_WRAPPER
    CC_WRAPPER := $(CCACHE_EXEC)
  endif
  ifndef CXX_WRAPPER
    CXX_WRAPPER := $(CCACHE_EXEC)
  endif
endif
endif
