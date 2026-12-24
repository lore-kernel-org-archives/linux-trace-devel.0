Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148290;
	b=pH5o3/KsmxMWAciRgb93SwmIHmMO5DffbYOInHTDL8KBBhvJgopkPB5L+GvbbznWcAa0
	 7sH2LeNsJZOZEjypMBq84oOWpBIGJ1ssveIQUXX1UAJVg51qa7npFzn49kI+8AXdlIh78
	 cZmpPMGS4gtUk/+W6gUFRUXj7eStg14KYGXQoe1MbIAm4qpYFJhD/4ypufC6gTx6KaIcF
	 +jY6EIdBX0Vya+XUkiy8X+Bj2l329aim5fGbxShLHFZEU9y6EYxdSgROPxPZbHH2F99wQ
	 Ovzef92h8OEsojd3vNaD6uKw11NHEY/6eWWX7pttd7evh8K5ojIuisfMg2c8mhvBcaQ==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148290;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=mxWGQlXtPAe5B5p4/divCdFIvILdS+KByn6M3IMA3YA=;
	b=XGaVnbuM+CQYrNkSCqT6+zBcZ49evQC3vTrte4v03IVtir5HRSse7Z2rWEbPB/W3Te9I
	 iTW9VM+1d3nPixjCNdjMN7i9CDE6axlJMO5cxZIrUlk40Dut6QCC90H+KHze17gvs5UCy
	 55/nxH1bfM0UGU64zRZeRskw9EkHHzlILPe9ad1JcxZ4XeANFSu9ny1z3eI9oz7Zw3C8g
	 E8Mu4Js1GOrCV/f/zjtBoJHmXlD6A30+O1qyrzrRu1yo5fX1542xva2IjXiypbhtEFMYv
	 TvcIeA5IEQF+RPay6hNARLU53NnVs9GJsKTdY2lL/9fYbqrRTAwfuAkD3YlVd2I8S7w==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 90B3160A2601
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 82B4B1F0154A;
	Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVl-00000009hw3-3Xvj;
	Thu, 24 Dec 2026 16:38:09 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 79/85] libtraceevent: Check that BTF data holds the header and sections it describes
Date: Thu, 24 Dec 2026 16:31:11 -0500
Message-ID: <20261224213805.2312680-80-rostedt@goodmis.org>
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

btf_init() reads the BTF header from the data passed to tep_load_btf()
without checking that the data is that large: tep_load_btf(tep, buf, 2)
reads past the end of its copy of buf. It then checks only that the
offset of the strings is within the data, not the end of the strings,
nor that they start after the header: the string lookups, bounded by
str_len, can read past the end of the data too. The warning also prints
str_len for a bad str_off.

Refuse data smaller than the header, a header larger than the data, and
types or strings that do not fit in the data after the header.

Add such data to the BTF unit test, which reads past the end of it, and
fails 3 checks, without this change.

Fixes: 87f30d98e3cd ("libtraceevent: Add loading of BTF to the tep handle")
Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 src/trace-btf.c              | 52 +++++++++++++++++++++++++++++++-----
 utest/traceevent-api-utest.c | 51 +++++++++++++++++++++++++++++++++++
 2 files changed, 96 insertions(+), 7 deletions(-)

diff --git a/src/trace-btf.c b/src/trace-btf.c
index 3a60a46d9dde..3ab1a3bdd988 100644
--- a/src/trace-btf.c
+++ b/src/trace-btf.c
@@ -213,17 +213,26 @@ static int load_types(struct tep_btf *btf)
 		return -1;
 
 	for (type = start; (void *)type < end;) {
-		if (add_type(btf, type))
+		/* The type, and the data after it, must be in the types */
+		if (end - (void *)type < (long)sizeof(*type)) {
+			tep_warning("Type past the end of the types\n");
 			return -1;
-		if (BTF_INFO_KIND(type->info) == BTF_KIND_FUNC) {
-			if (add_func(btf, type))
-				return -1;
 		}
 		size = btf_type_size(type);
 		if (size < 0) {
 			tep_warning("Invalid type %d\n", BTF_INFO_KIND(type->info));
 			return -1;
 		}
+		if (end - (void *)type < size) {
+			tep_warning("Type past the end of the types\n");
+			return -1;
+		}
+		if (add_type(btf, type))
+			return -1;
+		if (BTF_INFO_KIND(type->info) == BTF_KIND_FUNC) {
+			if (add_func(btf, type))
+				return -1;
+		}
 		type = (void *)type + size;
 	}
 
@@ -245,11 +254,19 @@ __hidden void btf_free(struct tep_btf *btf)
 static struct tep_btf *btf_init(void *raw_data, size_t data_size)
 {
 	struct tep_btf *btf;
+	size_t size;
 
 	btf = calloc(1, sizeof(*btf));
 	if (!btf)
 		return NULL;
 
+	/* The header must be there to be read */
+	if (data_size < BTF_HDR_MIN_LEN) {
+		tep_warning("BTF data (%zu) smaller than its header %zu",
+			    data_size, BTF_HDR_MIN_LEN);
+		goto fail;
+	}
+
 	btf->raw_data = malloc(data_size);
 	if (!btf->raw_data)
 		goto fail;
@@ -274,9 +291,24 @@ static struct tep_btf *btf_init(void *raw_data, size_t data_size)
 		goto fail;
 	}
 
-	if (btf->hdr->str_off > data_size) {
-		tep_warning("String header (%d) greater than data size %zd",
-			    btf->hdr->str_len, data_size);
+	if (btf->hdr->hdr_len > data_size) {
+		tep_warning("Header (%u) greater than data size %zu",
+			    btf->hdr->hdr_len, data_size);
+		goto fail;
+	}
+
+	/* The types and the strings must be in the data after the header */
+	size = data_size - btf->hdr->hdr_len;
+
+	if ((unsigned long long)btf->hdr->type_off + btf->hdr->type_len > size) {
+		tep_warning("Types (%u at %u) past the end of the data (%zu)",
+			    btf->hdr->type_len, btf->hdr->type_off, size);
+		goto fail;
+	}
+
+	if ((unsigned long long)btf->hdr->str_off + btf->hdr->str_len > size) {
+		tep_warning("Strings (%u at %u) past the end of the data (%zu)",
+			    btf->hdr->str_len, btf->hdr->str_off, size);
 		goto fail;
 	}
 
@@ -284,6 +316,12 @@ static struct tep_btf *btf_init(void *raw_data, size_t data_size)
 
 	btf->strings = btf->data + btf->hdr->str_off;
 
+	/* The last string must end in the strings, for any name read */
+	if (btf->hdr->str_len && btf->strings[btf->hdr->str_len - 1] != '\0') {
+		tep_warning("BTF strings do not end with a nul byte");
+		goto fail;
+	}
+
 	if (load_types(btf) < 0)
 		goto fail;
 
diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index ea58bbbf5da1..038dcb9abf09 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -3284,6 +3284,22 @@ static char *btf_load_magic(struct tep_handle *tep, struct btf_blob *blob,
 	return out;
 }
 
+/* Load the first @size bytes of @blob from the heap, to catch reads past them */
+static int btf_load_size(struct tep_handle *tep, struct btf_blob *blob,
+			 size_t size)
+{
+	void *data;
+	int ret;
+
+	data = malloc(size);
+	if (!data)
+		return -2;
+	memcpy(data, blob, size);
+	ret = tep_load_btf(tep, data, size);
+	free(data);
+	return ret;
+}
+
 /* Print @nmem of @args of @func into @s, return what was printed */
 static const char *btf_print(struct tep_handle *tep, struct trace_seq *s,
 			     void *args, int nmem, int size, const char *func,
@@ -3412,6 +3428,41 @@ static void test_btf_list_args(void)
 	CU_TEST(out != NULL && strstr(out, "Invalid BTF header"));
 	free(out);
 
+	/* Data too small for its header, or for what the header says */
+	CU_TEST(btf_load_size(tep, &blob, 2) == -1);
+	CU_TEST(btf_load_size(tep, &blob, offsetof(struct btf_blob, str_len)) == -1);
+	/* (The blob may have padding after the strings) */
+	CU_TEST(btf_load_size(tep, &blob, offsetof(struct btf_blob, strings) +
+			      sizeof(btf_strings) - 1) == -1);
+	blob.hdr_len = sizeof(blob) + 1;
+	CU_TEST(btf_load_size(tep, &blob, sizeof(blob)) == -1);
+	blob.hdr_len = offsetof(struct btf_blob, types);
+	blob.type_off = 0xfffffff0;
+	CU_TEST(btf_load_size(tep, &blob, sizeof(blob)) == -1);
+	blob.type_off = 0;
+	blob.str_off = 0xfffffff0;
+	CU_TEST(btf_load_size(tep, &blob, sizeof(blob)) == -1);
+	blob.str_off = sizeof(btf_types);
+	blob.str_len = sizeof(blob) - offsetof(struct btf_blob, strings) + 1;
+	CU_TEST(btf_load_size(tep, &blob, sizeof(blob)) == -1);
+	blob.str_len = sizeof(btf_strings);
+	CU_TEST(btf_load_size(tep, &blob, sizeof(blob)) == 0);
+	{
+		/* A type that does not fit in the types */
+		struct btf_blob cut = blob;
+
+		cut.type_len = 4;
+		cut.str_off = 4;
+		cut.str_len = 0;
+		CU_TEST(btf_load_size(tep, &cut,
+				      offsetof(struct btf_blob, types) + 4) == -1);
+
+		/* Strings that do not end with a nul */
+		cut = blob;
+		cut.strings[sizeof(btf_strings) - 1] = 'x';
+		CU_TEST(btf_load_size(tep, &cut, sizeof(cut)) == -1);
+	}
+
 	CU_TEST_FATAL(tep_load_btf(tep, &blob, sizeof(blob)) == 0);
 
 	/* Returns the number of arguments, and lists them */
-- 
2.53.0

