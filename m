Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148290;
	b=1IW4b4f0alPObtcvXq/DjbYgvN2hYfPsp/i8Sx4tRc+b2BYeDjkhT9xpd9gJbvKUJk+d
	 4nhZGGJcqs1ESdOZNNYk4+SHN2N/bjOeNRlyQkNETwyTPCSJLofVYborassStRYkaVLz3
	 DUejo8asU/xc/HB+6NMdnBPjU0mpOgnJxxR9I7r+3R7UTvCt8QHvVTHyJkz2JSr1MyPRk
	 aks06SNPdEe1xTpdUSJNb3rvT6E94vlDMiGO7MLICnFxLLBXfnHk5ckCNWARhpaHQp4QB
	 YnjrfN7gFZMtQc9hn/83iMSHRFwaFsbxVr5mjE2ZL10ht+ysBLnwDw6PY07OKXdd6XA==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148290;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=OS48uI2XVfX1ckJZC/DYpyKpjwwPskzoqH0sNV1nKR0=;
	b=Q0Rdd9zGqztAmzPou7qkZ08YM3A+JghW8gQSXOOMDl2yuXNsJObN1QZ2j8sT2b3LFjsu
	 fojMXYb81dHTO+FUnsGw3V8+0hqSYlQFDNY0LFMttHtO+mSLrW6LD2/htQgmb5aX5DCxf
	 NaG1I5N7Hy0nzMeb/w4zvv1hSnFiyY4XU5XQU92/nSc136TOnvLwP4WE1d94X3CXpAB9S
	 v35gvji6IIProFKO6Lj9mvhEdjo2yaQtxKViFqrg/1jYbgvfoeztVl97h2u7i2Y/NB47f
	 R8Nli7E4gH5i0R+VtQlRfmGcFAN7qog6mNxS/OXb/K2hq9/Dn7pSSp4piK8SVOORK5Q==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 034F4606A69C
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id E99DE1F00AEA;
	Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVl-00000009hu6-0plC;
	Thu, 24 Dec 2026 16:38:09 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 55/85] libtraceevent: Fix the swapped BTF magic warnings
Date: Thu, 24 Dec 2026 16:30:47 -0500
Message-ID: <20261224213805.2312680-56-rostedt@goodmis.org>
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

btf_init() refuses BTF whose magic is not 0xeb9f, and warns about why.
The two warnings are the wrong way round: a magic of 0x9feb, which is BTF
written in the other byte order, says "Invalid BTF header", and any other
magic says "BTF does not match endianess of this machine".

Test for 0x9feb, not against it. The BTF unit test now loads its blob
with both magics and checks the warning for each.

Fixes: 87f30d98e3cd ("libtraceevent: Add loading of BTF to the tep handle")
Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 src/trace-btf.c              |  2 +-
 utest/traceevent-api-utest.c | 44 ++++++++++++++++++++++++++++++++++++
 2 files changed, 45 insertions(+), 1 deletion(-)

diff --git a/src/trace-btf.c b/src/trace-btf.c
index 333470c04083..45583434982a 100644
--- a/src/trace-btf.c
+++ b/src/trace-btf.c
@@ -260,7 +260,7 @@ static struct tep_btf *btf_init(void *raw_data, size_t data_size)
 
 	/* Currently only same endianess is supported */
 	if (btf->hdr->magic != 0xeb9f) {
-		if (btf->hdr->magic != 0x9feb)
+		if (btf->hdr->magic == 0x9feb)
 			tep_warning("BTF does not match endianess of this machine");
 		else
 			tep_warning("Invalid BTF header");
diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index a1b0e899c832..7ce240a9d41a 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -2943,6 +2943,36 @@ struct btf_blob {
 	char		strings[sizeof(btf_strings)];
 };
 
+struct btf_magic_load {
+	struct tep_handle	*tep;
+	struct btf_blob		*blob;
+	int			ret;
+};
+
+static void btf_magic_load(void *data)
+{
+	struct btf_magic_load *l = data;
+
+	l->ret = tep_load_btf(l->tep, l->blob, sizeof(*l->blob));
+}
+
+/* Load @blob with @magic, return what was warned */
+static char *btf_load_magic(struct tep_handle *tep, struct btf_blob *blob,
+			    unsigned short magic, int *ret)
+{
+	struct btf_magic_load l = { .tep = tep, .blob = blob };
+	unsigned short save = blob->magic;
+	char *out;
+
+	blob->magic = magic;
+	tep_set_loglevel(TEP_LOG_WARNING);
+	out = capture_stderr(btf_magic_load, &l);
+	tep_set_loglevel(TEP_LOG_CRITICAL);
+	blob->magic = save;
+	*ret = l.ret;
+	return out;
+}
+
 static void test_btf_list_args(void)
 {
 	struct btf_blob blob = {
@@ -2956,6 +2986,8 @@ static void test_btf_list_args(void)
 	};
 	struct tep_handle *tep;
 	struct trace_seq s;
+	char *out;
+	int ret;
 
 	memcpy(blob.types, btf_types, sizeof(btf_types));
 	memcpy(blob.strings, btf_strings, sizeof(btf_strings));
@@ -2967,6 +2999,18 @@ static void test_btf_list_args(void)
 	/* No BTF loaded */
 	CU_TEST(tep_btf_list_args(tep, &s, "test_func") < 0);
 
+	/* BTF of the other byte order is refused as such */
+	out = btf_load_magic(tep, &blob, 0x9feb, &ret);
+	CU_TEST(ret < 0);
+	CU_TEST(out != NULL && strstr(out, "does not match endianess"));
+	free(out);
+
+	/* Anything else is not BTF */
+	out = btf_load_magic(tep, &blob, 0x1234, &ret);
+	CU_TEST(ret < 0);
+	CU_TEST(out != NULL && strstr(out, "Invalid BTF header"));
+	free(out);
+
 	CU_TEST_FATAL(tep_load_btf(tep, &blob, sizeof(blob)) == 0);
 
 	/* Returns the number of arguments, and lists them */
-- 
2.53.0

