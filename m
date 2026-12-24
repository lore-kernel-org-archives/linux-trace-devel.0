Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148290;
	b=ZivB0zAM5JWB1gHnc9Y3mtUZYXE/PNAoAo1SfS0DDOxhHX2cf5vGZGmv0GoA42puW5Pe
	 /7z6RyKS/xpWMAeuJ8y7TQ8tZuDdjVEl5SghuEbGFc68W825BQ9UrOQ46PD8zoJ6GGtiU
	 Wcr+y0n/lfJOMwaQYOV3hbv0r+xBat8NzMTet69EAw7wNcNs5oh+4gv5hYkUNOlIxPZc+
	 GN4voGq2Gw8jm2MDZqzYBUVE+6drMM3Mqn3VnCtxF8wvQHyq1bTaG9878AE+fJzoUGqMp
	 x0x2ONzHrm2R+4F10y2wGymnuV1h8COVs9bi+I0ppxmyU8dnW2L3mvzjQWl3H3ENeSA==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148290;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=SEUZzYGIk+chZacDuxm++8P2WHSswozJM2V50tJslCM=;
	b=R4nxP59j29Wy9+pAzKXnOBhEhl0hKoVU4brOQYJXYGDJ80MKg6nb2kzxg8CMDgvCaRgY
	 QpSou6jQKAXy35W84N9w6vrY3rOjUFOBf7jCP2ggEOrZPZPu1Ije1/ylqeA/0H/4Z7dN2
	 sOYDVHAXTf1h6eFlhc+3vJfqa1y8PyaA6EmyIbUsoBtLQWw1vjb9hxSw7wYAujR/VTqby
	 ZhA48FiyZ0bubDkGaVKx/wzAr8yOd4J7BWmyIAN6TuIgqkkKgmFPzm0UwLIcXa7cBUuGG
	 kura37k86PBGPIlPKVDyCo7fujvblCj4ilo+9p/RlWJ3zdcSxtIfwcQNde1Mwb7vX7g==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 47588606A6B5
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 36F031F000DD;
	Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVl-00000009huk-1iR8;
	Thu, 24 Dec 2026 16:38:09 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 63/85] libtraceevent: Correct the man page of tep_print_num/func_field()
Date: Thu, 24 Dec 2026 16:30:55 -0500
Message-ID: <20261224213805.2312680-64-rostedt@goodmis.org>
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

The libtraceevent-field_print man page says that tep_print_num_field()
and tep_print_func_field() return 1 on success and 0 if the buffer is
full, and that tep_print_func_field() prints the function name and its
address. None of that is what they do:

 - Both return what trace_seq_printf() returns: the number of characters
   printed with the format, or 0 if the trace_seq is no longer usable.
   The buffer grows, so it is never "full".

 - tep_print_func_field() passes one string to the format: the function
   name and the offset of the address in it, "name/0xoffset", or the
   address in hex when no function is found.

Describe that, and also what the format must take (an unsigned long long
for tep_print_num_field(), a string for tep_print_func_field()), that the
field must be a 1, 2, 4 or 8 byte number, and the error message printed
when err is set.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 Documentation/libtraceevent-field_print.txt | 29 +++++++++++++++------
 1 file changed, 21 insertions(+), 8 deletions(-)

diff --git a/Documentation/libtraceevent-field_print.txt b/Documentation/libtraceevent-field_print.txt
index 3844fd1b62f1..58300a3c0f4a 100644
--- a/Documentation/libtraceevent-field_print.txt
+++ b/Documentation/libtraceevent-field_print.txt
@@ -40,16 +40,25 @@ them.
 The *tep_print_num_field()* function prints a numeric field with given format
 string. A search is performed in the _event_ for a field with _name_. If such
 field is found, its value is extracted from the _record_ and is printed in the
-_s_, according to the given format string _fmt_. If the argument _err_ is
-non-zero, and an error occures - it is printed in the _s_.
+_s_, according to the given format string _fmt_. The value is passed to _fmt_
+as an unsigned long long, so _fmt_ must have exactly one conversion for it,
+such as "%llu", "%lld" or "%llx". The field must be a number of 1, 2, 4 or 8
+bytes; any other field (a string, for example) is an error.
 
 The *tep_print_func_field()* function prints a function field with given format
 string.  A search is performed in the _event_ for a field with _name_. If such
 field is found, its value is extracted from the _record_. The value is assumed
-to be a function address, and a search is perform to find the name of this
-function. The function name (if found) and its address are printed in the _s_,
-according to the given format string _fmt_. If the argument _err_ is non-zero,
-and an error occures - it is printed in _s_.
+to be a function address, and a search is performed to find the function it
+is in. The result is passed to _fmt_ as a string, so _fmt_ must have exactly
+one "%s" conversion for it. If a function is found, the string is the function
+name and the offset of the address in it, in hex: "name/0xoffset", e.g.
+"schedule/0x41". Otherwise it is the address itself, in hex with at least 8
+digits: "0xffffffffb8a70041". As for *tep_print_num_field()*, the field must
+be a number of 1, 2, 4 or 8 bytes.
+
+For both functions, if the field is not found or cannot be read as a number,
+nothing is printed with _fmt_. If the argument _err_ is then non-zero, the
+message CAN'T FIND FIELD "_name_" is printed in _s_ instead.
 
 The *tep_record_print_fields()* prints the field's name followed by its value
 for all record's field.
@@ -60,8 +69,12 @@ defined by the _select_mask_ bit mask.
 
 RETURN VALUE
 ------------
-The *tep_print_num_field()* and *tep_print_func_field()* functions return 1
-on success, -1 in case of an error or 0 if the print buffer _s_ is full.
+The *tep_print_num_field()* and *tep_print_func_field()* functions return the
+number of characters printed with _fmt_ on success, which is the return value
+of *trace_seq_printf(3)*: 0 if _s_ cannot be written to (it failed to grow
+its buffer, now or before, or was destroyed). They return -1 if the field is not
+found or cannot be read as a number, also when _err_ is non-zero and the
+error message is printed in _s_.
 
 EXAMPLE
 -------
-- 
2.53.0

