Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=216.40.44.12
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798055510;
	b=2O6CiLBBcBNIZDLGKnFObgo4r60jlslwAbnstmEVJp+7aAf2wE0dFpMNYs5dlD9L4XK8
	 UatpVeB85SU6lNbs6PAaXO5qpnoYS+EV5GlbA7MdNQNk0QtC4o6n4azzA0MX/msXO6bkE
	 7UCsN3Lwn4n87i8PM0bh7gwOahEyGjtkhraFezjkI4ojZGO3atonIJk46DSNGPa167Y8J
	 5TDx3XE6pNrVMyi4TcuJAOboAFL01fMxoogmd5y26ZrF/dO0b4s7XKKxonRQnBA+a2djT
	 8hbCpAhq1/8CetCD5ENrEb24C87x6yaZLrZdFJwPlVXy1zFCs1TmUKSF5+HzpQdVq9Q==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798055510;
	h=DMARC-Filter:Received:Received:Date:From:To:Subject:Message-ID:
	 X-Mailer:MIME-Version:Content-Type:Content-Transfer-Encoding:
	 X-Rspamd-Server:X-Rspamd-Queue-Id:X-Stat-Signature:X-Spam-Status:
	 X-Session-Marker:X-Session-ID:DKIM-Signature:X-HE-Tag:X-HE-Meta;
	bh=dguODB+t95A//n68eNbu8YsUR7KmtQvgBgwvC3u+1l4=;
	b=seEg+xc3boOF649NMcZsD0DYORbMb5WI8WoAhFQUiDoYVZWcNrzLyNTL1ojjwVTdmr72
	 6ab+6ecrYO4UByXrMJ+v/87oL+dqhYCiFKz3/gVNGt6xV1FfBqiqAVdj6OnKnOQ+3aqGP
	 yrluv2PXr4Q00akBBJ9ruYpMDokENtOjGqMej56BgA7xulyddKxvIjW1e0YRYfaAZvo7r
	 rO8M5uY+VHhtqe0WnPHb5o+GlQ13VYlaaQbmm8fv1HHUpWhr+O8hLdofyc1r4wWWB4Wz1
	 XkvIpEFYNZ9iIbgvZCkV4UPycEMu9OyMJhcnCXaic0Chu3/DB/Ua4cJysQ5Ex/la+0A==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=goodmis.org;
	spf=pass smtp.mailfrom=goodmis.org;
	dkim=pass header.d=goodmis.org header.i=@goodmis.org header.a=rsa-sha256 header.s=dkim1 header.b=MA1ZCR5S;
	arc=none smtp.remote-ip=216.40.44.12
Received: from relay.hostedemail.com (smtprelay0012.hostedemail.com [216.40.44.12])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 7E59F606A31A
	for <linux-trace-devel@vger.kernel.org>; Wed, 23 Dec 2026 19:51:49 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org 7E59F606A31A
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=none dis=none) header.from=goodmis.org
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=goodmis.org
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key, unprotected) header.d=goodmis.org header.i=@goodmis.org header.a=rsa-sha256 header.s=dkim1 header.b=MA1ZCR5S
Received: from omf20.hostedemail.com (lb01a-stub [10.200.18.249])
	by unirelay03.hostedemail.com (Postfix) with ESMTP id 0B7FEA0927
	for <linux-trace-devel@vger.kernel.org>; Wed, 23 Dec 2026 19:51:42 +0000 (UTC)
Received: from [HIDDEN] (Authenticated sender: rostedt@goodmis.org) by omf20.hostedemail.com (Postfix) with ESMTPA id CBF8020026
	for <linux-trace-devel@vger.kernel.org>; Wed, 23 Dec 2026 19:51:40 +0000 (UTC)
Date: Wed, 23 Dec 2026 14:51:39 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: Linux Trace Devel <linux-trace-devel@vger.kernel.org>
Subject: [PATCH] libtracefs: Shut up compiler unused yynerrs set but not
 used warning
Message-ID: <20261223145139.6effefe5@gandalf.local.home>
X-Mailer: Claws Mail 3.20.0git84 (GTK+ 2.24.33; x86_64-pc-linux-gnu)
X-Mailing-List: linux-trace-devel@vger.kernel.org
List-Id: <linux-trace-devel.vger.kernel.org>
List-Post: <mailto:linux-trace-devel@vger.kernel.org>
List-Help: <mailto:linux-trace-devel+help@vger.kernel.org>
List-Subscribe: <mailto:linux-trace-devel+subscribe@vger.kernel.org>
List-Unsubscribe: <mailto:linux-trace-devel+unsubscribe@vger.kernel.org>
List-Owner: <mailto:linux-trace-devel+owner@vger.kernel.org>
Precedence: list
MIME-Version: 1.0
Content-Type: text/plain; charset=UTF-8
Content-Transfer-Encoding: quoted-printable
X-Rspamd-Server: rspamout07
X-Rspamd-Queue-Id: CBF8020026
X-Stat-Signature: yeaigrzukpkakumx3rwq5fc1ckmi4ntg
X-Session-Marker: 726F737465647440676F6F646D69732E6F7267
X-Session-ID: U2FsdGVkX1/U8IuQmSxcsW1nqqqUm5WAx8g/zVHFiis=
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=goodmis.org; h=date:from:to:subject:message-id:mime-version:content-type:content-transfer-encoding; s=dkim1; bh=dguODB+t95A//n68eNbu8YsUR7KmtQvgBgwvC3u+1l4=; b=MA1ZCR5STk4/AhO37x8qBxe2wbskvkhz8J57fxWLFwgGap8u6ecy4ioEQNGuOea65ObyOTzXHXrA28N9gTvGJdjLxTWdk7YbeF262aU0E7A2IaqBh5l0KiBokRezZEePTh0/MWAPwylTYVMONR2eyAG6SvsfpxhVEtbp6zn6kdg=
X-HE-Tag: 1798055500-486666
X-HE-Meta: U2FsdGVkX18+ynUlCbxEczWH4dtBbSakRBo1oBCVKnV/MFtmGy5Jy1lrH+pSilj98jFD+MRUeSOeOqSz9m7wdm3UVascyaMO46pWVA7U2DbqLRViptqzBUcFwEb6R60K3I4YGiEnlFAjxqmabhkHiRCrGbyLRlhh4U5K7OAnS8RWT3N9aJBlfiwzNqRX30b1yWRVA0RkfmY4JecAFPxCvwYpl2KzZHZiTkmrqZ2u+7S2lehT5+T87UE58h6MMqZc/PHrymiamxsBbzRhDVtk86s3qHjoGaSK75PZOx+4+VjSbVQ52WWGCyeyd/z0lTcV7HsPeOydNxuc2e8Df5c1/SM2vZ8Iu0ln5OYiauDkE0WqdzPNIMK7rpQ7LDUnOHui

From: Steven Rostedt <rostedt@goodmis.org>

As bison adds a yynerrs variable to count the number of errors that occur,
nothing in sqlhist references it. This causes the compiler to give the
following warning:

sqlhist.tab.c: In function =E2=80=98tracefs_parse=E2=80=99:
sqlhist.tab.c:73:25: warning: variable =E2=80=98tracefs_nerrs=E2=80=99 set =
but not used [-Wunused-but-set-variable=3D]
   73 | #define yynerrs         tracefs_nerrs
      |                         ^~~~~~~~~~~~~
sqlhist.tab.c:992:9: note: in expansion of macro =E2=80=98yynerrs=E2=80=99
  992 |     int yynerrs =3D 0;
      |         ^~~~~~~

Add a "if (yyerrs < 0)" test (which will never be true), to shut up that
warning.

Signed-off-by: Steven Rostedt <rostedt@goodmis.org>
---
 src/sqlhist.tab.c | 2 +-
 src/sqlhist.y     | 2 +-
 2 files changed, 2 insertions(+), 2 deletions(-)

diff --git a/src/sqlhist.tab.c b/src/sqlhist.tab.c
index 8c24b36fa3b4..9e50fc385930 100644
--- a/src/sqlhist.tab.c
+++ b/src/sqlhist.tab.c
@@ -1470,7 +1470,7 @@ yyreduce:
=20
   case 60: /* match: item EQ item  */
 #line 244 "sqlhist.y"
-                { CHECK_RETURN_VAL(tfs_add_match(sb, (yyvsp[-2].expr), (yy=
vsp[0].expr))); }
+                { if (yynerrs < 0) printf("Shutup unused yynerrs message\n=
"); CHECK_RETURN_VAL(tfs_add_match(sb, (yyvsp[-2].expr), (yyvsp[0].expr)));=
 }
 #line 1475 "sqlhist.tab.c"
     break;
=20
diff --git a/src/sqlhist.y b/src/sqlhist.y
index 96609bb9c12d..df9dc6f0b36a 100644
--- a/src/sqlhist.y
+++ b/src/sqlhist.y
@@ -241,7 +241,7 @@ join_clause :
=20
 match :
    item '=3D' item { CHECK_RETURN_VAL(tfs_add_match(sb, $1, $3)); }
- | item EQ item { CHECK_RETURN_VAL(tfs_add_match(sb, $1, $3)); }
+ | item EQ item { if (yynerrs < 0) printf("Shutup unused yynerrs message\n=
"); CHECK_RETURN_VAL(tfs_add_match(sb, $1, $3)); }
=20
  ;
=20
--=20
2.53.0

