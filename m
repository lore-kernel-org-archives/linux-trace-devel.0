Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148289;
	b=fNP9Jvq90B1ka9o6RpXlhzG9BC083P6QFUs3Jo4HwxkozyvqxgOFUb57SRqUmi/i6KpO
	 o63kVsmh05Wsgykm+5kQtVMQBMY2p5e7BfnhSTgus3B6gKgZReDF6+jRqBDPie7VRck1f
	 lYeDk/hID4+DVZrHAfhv26WF3mCm+OiZAfIztVXjBCDGp2cjxsPa/28Hd0JmRYxl6vdr4
	 5MhyiSxtN5YNy2zZog8ylwfYfoG499V1SSJoYAyvo7E11eSZLgTMo/ooy9pvrQujo8mgQ
	 8OPdj9rh+THBxcKdWFX1sttoR+QFMzYUT/RVtcH0pWwxN5ypiF0DmgGIrtcb8aZZwKg==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148289;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=txXrB4aNMGOWACADDIQyj64z86gGrI4w/h8sTmJk+ts=;
	b=qxbzHli0L4ebEHjaMMgADtyTwNLDlFIqeQSZP31h2WlfPdNwotQem17NEyQawMQ8KdlE
	 TteYOtyA4AyRnG0I02HiW43E0f75KIuINPcSJdW8i3ZTa5NJ3UlJj4ResvGDYkRnhAKHi
	 tSJkdGkz1c2Qq/jh1hbkpZ42FKhvlIiCnch5hUbrYjAbGqj1PTLKgFd6kgWJjmNh7KVm7
	 cTG9s2qd+VU9TJo/on8Mdae2sXrxmFpBqZZtbEhPEjxhcTgN+H9ug7ezOtPMmC0fghTGr
	 4OW8GzLWiuUfRey0XBJUQd+TBVHsGBLJMWkEs1JyAV/laRdeQyJ9N8R6GBWFyqV1Wlg==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 2DB0C606A33E
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 1EDBD1F000DA;
	Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVk-00000009hrw-20iw;
	Thu, 24 Dec 2026 16:38:08 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 28/85] libtraceevent: Fix tep_data_pid_from_comm() returning the same pid again
Date: Thu, 24 Dec 2026 16:30:20 -0500
Message-ID: <20261224213805.2312680-29-rostedt@goodmis.org>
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

tep_data_pid_from_comm() can be called again with the cmdline it
returned, to find the next pid with the same comm. Once the comms are
sorted into an array (which the first lookup of a comm by pid does),
it starts searching at the passed in cmdline instead of the one after
it ("cmdline = next++" assigns the old value), so it returns the same
cmdline again, and a loop over the pids of a comm never ends.

Start the search after the passed in cmdline. The unit test that
collects the pids of "init" gets the first one over and over.

Fixes: c2e25b9c6805 ("tools lib traceevent: Add pevent_data_pid_from_comm()")
Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 src/event-parse.c | 2 +-
 1 file changed, 1 insertion(+), 1 deletion(-)

diff --git a/src/event-parse.c b/src/event-parse.c
index b216ff0d7590..f23c233f6ea7 100644
--- a/src/event-parse.c
+++ b/src/event-parse.c
@@ -7618,7 +7618,7 @@ struct tep_cmdline *tep_data_pid_from_comm(struct tep_handle *tep, const char *c
 		    next >= tep->cmdlines + tep->cmdline_count)
 			next = NULL;
 		else
-			cmdline  = next++;
+			cmdline = next + 1;
 	}
 
 	if (!next)
-- 
2.53.0

