Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148288;
	b=fiMG7ABQFHFQVfjaNUc9+lZQdPpFe2cDYIrJsR5uxXbLltWrazOkZb/uR0Zfu5JaLvKZ
	 BU8A+VZ20025sxPrBEd+yNV272FDk5FfiFzslOh8O2z8n/lrkkBRV7o3D8hheKWBAlpLb
	 7GMmjTvIfPVICQyqI7DsYjjM1ypLyzluJ3XLjyGkHevAE70R7KfcYKIhQJEtByN9ZFiDd
	 BVOTRNTj3R+nmCU7zzkeDZ4ZznN0e96cZhWMJZ9WaumO8+Yl3uysfRuqyMIarX1hgumye
	 y+hrOIWtkuYmEojajalGlsf9nmRxqZUBYWOmQFJJ84wwJEwwFv5DrMPYjvUmIqXu+dQ==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148288;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=u9avrAVDu1TSiAT3jDPR7vopbc4s+Ht7eo7lyQ51UY0=;
	b=QMGHjW+Fjxqq4q8zyBB3QtlSmTyaW1/9JVacpBkf5xWU7VkHtBSDIsAULe5wpunDmiwC
	 sZKi4iKKg+KUWhg2uxk9jf9YQhKX9jfu75Kw/iYQSV0/kTTEdBlKI1Xj6HpP4qYbomaao
	 YMumhq1pp+SrGE0v3nVYYVULJP1TUZ6ugUdRvoWYhC5MRWgjibl2+wLZD9QkAtEkewr/7
	 XPaHV2IJYQURU9qvJhtlHxjvqL2FH8iYJq7rQLU6GuQmviIAh7QlVqFDBpK5hPfJ0eAk+
	 vquGPzkKYz4bKcVtxDJAwIRqTqGng9jLZXjYVNDjuKLWKTLNQzNZCfqwFmYzGlXJKuA==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id C66F5606A327
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:08 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 68AE31F000DA;
	Thu, 24 Dec 2026 21:38:08 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVj-00000009hqH-37IY;
	Thu, 24 Dec 2026 16:38:07 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 03/85] libtraceevent: Read string pointer fields in the byte order of the trace
Date: Thu, 24 Dec 2026 16:29:55 -0500
Message-ID: <20261224213805.2312680-4-rostedt@goodmis.org>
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

When a "%s" argument of a print format is a field of the size of a long
that is not an array, print_str_arg() takes it as the address of a
constant kernel string and looks it up in the strings loaded from
printk_formats. But it reads the address straight from the record with
a host load, ignoring the byte order of the trace data. When the data
is from a machine of the other endianness, the lookup fails and the
byte swapped address is printed instead of the string.

Read it with tep_read_number(), which swaps it if needed and still
reads only long_size bytes, which keeps traces of 32 bit machines
working on 64 bit ones and the other way around.

The unit test that prints such a field from big endian data on a
little endian host shows "cf362cbaffffffff" instead of "rcu_preempt".

Fixes: 6582b0aea1cc ("tools/events: Add files to create libtraceevent.a")
Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 src/event-parse.c | 8 +++++---
 1 file changed, 5 insertions(+), 3 deletions(-)

diff --git a/src/event-parse.c b/src/event-parse.c
index 7eedd55b1661..e1e4ab5dd9a3 100644
--- a/src/event-parse.c
+++ b/src/event-parse.c
@@ -5332,10 +5332,12 @@ static void print_str_arg(struct trace_seq *s, void *data, int size,
 			 * Traces recorded on 64 bit devices and processed
 			 * on 32-bit devices:
 			 * In this case, 64 bits must be read.
+			 *
+			 * The address is also in the byte order of the
+			 * recording machine.
 			 */
-			addr = (tep->long_size == 8) ?
-				*(unsigned long long *)(data + field->offset) :
-				(unsigned long long)*(unsigned int *)(data + field->offset);
+			addr = tep_read_number(tep, data + field->offset,
+					       tep->long_size);
 
 			/* Check if it matches a print format */
 			printk = find_printk(tep, addr);
-- 
2.53.0

