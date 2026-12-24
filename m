Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148290;
	b=ZLrn0KD+6/GHVkJ30LG14wuanbXzSuf+3dbVegvlwhn33mtMVebYfMcy/Rd+yW08ycVe
	 MmTH2MMRwXfsaYLJ2J/qoiE4uT13HqFODrdT1pVV7xeJuS0P5yWDSgItOAqeont/UaJpv
	 CzlDEy6denfkBPBDhFH0Ou8Iuie+VkHEWi679z7HGomIJ9+vN8xNn4Dhx9GajazYuMYII
	 tWfhdrqzJDvM4LwJ2xhbIiNSwAjva5VwRIcys67KzYUYldHuVVaU/Ygcr9xcxrCCZmHuL
	 ng9nSV4DeOILmMltjMSeEeLaAsGcW7MRRdlzF09DyQFZwQJG2y0hrrwYysL5zSJym6w==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148290;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=vr0Ffz/rbbEm4m0v6xS2S4Ssf2PujQZu8P28baBgX28=;
	b=mKVpDbI+cNdka5YjHKTt7qdrYpnnSV6ClWGQnvBjJdV99D2j2KIKTg7KGZh1HtmBGuNq
	 ro8JlNTKAeX15oqAEwlyNKBOpO+IYFPQreqcFzgyMBwinFFg6wWxF9MZ7ecFYz7bB3w1A
	 7qMsYkny9JnFLTOfdts0FMAVookXlQv39SYENqA6wpxnEiqaVfVI9wo1vykCmp0EG8G3v
	 dBs9vNwLZv7LEQaZnDudRffOovBjTwru0TMNPLseyCSzZJ/+teOR/4Cmb7tWh7eEJ5Da/
	 61YImMslYoX+JMJsPO3Ms5st65+T44XDHy2W++tFeYPesnsTV3fRSMHscaNw3Oq3x2g==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 3F355606A6B1
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 2E6C21F00AE9;
	Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVl-00000009huf-1bbw;
	Thu, 24 Dec 2026 16:38:09 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 62/85] libtraceevent: Describe what tep_btf_print_args() writes and returns
Date: Thu, 24 Dec 2026 16:30:54 -0500
Message-ID: <20261224213805.2312680-63-rostedt@goodmis.org>
X-Mailer: git-send-email 2.53.0
In-Reply-To: <20261224213805.2312680-1-rostedt@goodmis.org>
References: <20261224213805.2312680-1-rostedt@goodmis.org>
X-Mailing-List: linux-trace-devel@vger.kernel.org
List-Id: <linux-trace-devel.vger.kernel.org>
List-Post: <mailto:linux-trace-devel@vger.kernel.org>
List-Help: <mailto:linux-trace-devel+help@vger.kernel.org>
List-Subscribe: <mailto:linux-trace-devel+subscribe@vger.kernel.org>
List-Unsubscribe: <mailto:linux-trace-devel+unsubscribe@vger.kernel.org>
List-Owner: <mailto:linux-trace-devel+owner@vger.kernel.org>
Precedence: list
MIME-Version: 1.0
Content-Transfer-Encoding: 8bit

From: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>

The libtraceevent-btf man page says only that tep_btf_print_args() uses
BTF to parse the arguments, and that it fails if the size is not valid
or the BTF is corrupted. Describe what it writes: "name=value" pairs,
how each kind of value is printed, the "..." when there are fewer values
than parameters, that a compiler suffix like ".isra.0" is ignored, and
the hex list, without "0x", that it writes when there is no BTF or the
function is not found, in which case it returns 0. Add a NULL function
name to the failures.

libtraceevent-btf-proto describes tep_btf_list_args() under the name
tep_btf_print_args(), and refers to a tep_btf_load(3) that does not
exist; fix both. In libtraceevent(3), mark the nmem and size parameters
of tep_btf_print_args() as parameters, like the others.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 Documentation/libtraceevent-btf-proto.txt |  4 ++--
 Documentation/libtraceevent-btf.txt       | 25 +++++++++++++++++++----
 Documentation/libtraceevent.txt           |  2 +-
 3 files changed, 24 insertions(+), 7 deletions(-)

diff --git a/Documentation/libtraceevent-btf-proto.txt b/Documentation/libtraceevent-btf-proto.txt
index 9a4ce15af1c9..3e4fa0ed8111 100644
--- a/Documentation/libtraceevent-btf-proto.txt
+++ b/Documentation/libtraceevent-btf-proto.txt
@@ -21,7 +21,7 @@ in the path of */sys/kernel/btf/vmlinux*. If this file is read into memory
 and passed to *tep_load_btf()* function, then it can be used to read the arguments
 of a given function, if that function data is found within the BTF file.
 
-The *tep_btf_print_args()* takes a _tep_ handle, a trace_seq _s_ pointer
+The *tep_btf_list_args()* takes a _tep_ handle, a trace_seq _s_ pointer
 (that was initialized by *trace_seq_init(3)*), and a _func_ string that is
 the name of the function to find the BTF information to use to print the function's prototype.
 If BTF is not loaded or the _func_ name is not found it will return a negative.
@@ -103,7 +103,7 @@ FILES
 
 SEE ALSO
 --------
-*tep_btf_load*(3), *tep_btf_print_args*(3), *libtraceevent*(3), *trace-cmd*(1)
+*tep_load_btf*(3), *tep_btf_print_args*(3), *libtraceevent*(3), *trace-cmd*(1)
 
 AUTHOR
 ------
diff --git a/Documentation/libtraceevent-btf.txt b/Documentation/libtraceevent-btf.txt
index 91be9006d022..b35362063a2e 100644
--- a/Documentation/libtraceevent-btf.txt
+++ b/Documentation/libtraceevent-btf.txt
@@ -33,16 +33,33 @@ The *tep_btf_print_args()* takes a _tep_ handle, a trace_seq _s_ pointer
 4 byte or 8 byte values, the _nmem_ that is the number of values in the _args_
 parameter, a _size_ that is either 4 or 8 to denote the size of each value in _args_,
 and a _func_ string that is the name of the function to find the BTF information
-to use for parsing. If BTF is not loaded or the _func_ name is not found it
-will just print a hex value of all the _args_ into the _s_ descriptor.
+to use for parsing. A _func_ with a suffix the compiler added, like
+"getname_flags.isra.0", is looked up without the suffix.
+
+If the function is found, each of its parameters is written to _s_ as
+"name=value", separated by ", ", with no surrounding parentheses. Signed
+integers are written in decimal, unsigned integers and pointers in hex with a
+"0x" prefix, and enums in decimal followed by the name of the matching
+enumerator in brackets, e.g. "3 [NAME]". Other types (structures, for example)
+are written as their type followed by the raw value in brackets; one larger than
+a long takes several values from _args_. If the function has more parameters
+than _nmem_ values in _args_, the list ends with "...". _nmem_ values beyond
+the function's parameters are ignored.
+
+If BTF is not loaded or the _func_ name is not found, it writes all _nmem_
+values of _args_ into _s_ in hex, without a "0x" prefix, separated by ", ",
+and returns 0.
 
 RETURN VALUE
 ------------
 *tep_load_btf()* function returns 0 on success.  It returns -1 on failure and
 the _raw_data_ will need to be freed by the caller.
 
-*tep_btf_print_args()* returns 0 on success and -1 on failure, which happens
-if the _size_ is not valid or the BTF file that was loaded is corrupted.
+*tep_btf_print_args()* returns 0 on success, including when there is no BTF
+or the function is not found in it. It returns -1 on failure, which happens if
+_func_ is NULL, if _args_ is not NULL and _size_ is not 4 or 8, or if the BTF
+information for _func_ is not that of a function (the BTF file that was loaded
+is corrupted).
 
 EXAMPLE
 -------
diff --git a/Documentation/libtraceevent.txt b/Documentation/libtraceevent.txt
index fba027e55467..a596284eff3c 100644
--- a/Documentation/libtraceevent.txt
+++ b/Documentation/libtraceevent.txt
@@ -171,7 +171,7 @@ KVM plugin calllbacks: (Defined by the application and complied with -rdynamic)
 BTF parsing:
 	int *tep_load_btf*(struct tep_handle pass:[*]_tep_, void pass:[*]_raw_data_, size_t _data_size_);
 	int *tep_btf_print_args*(struct tep_handle pass:[*]_tep_, struct trace_seq pass:[*]_s_, void pass:[*]_args_,
-		       int nmem, int size, const char pass:[*]_func_);
+		       int _nmem_, int _size_, const char pass:[*]_func_);
 	int *tep_btf_list_args*(struct tep_handle pass:[*]_tep_, struct trace_seq pass:[*]_s_, const char pass:[*]_func_);
 
 Trace sequences:
-- 
2.53.0

