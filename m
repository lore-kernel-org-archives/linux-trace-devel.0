Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148289;
	b=uLd8hwZL8eb+J3HMjD/pYS0x+zTUlFrO+yL28RwmGKdeg1YJxLtvlk8r9akDbSbIF+NG
	 I7ioYKnXrFnbuySvAL6ipdrBV/zuDL4K99eMwDbpfBQrMtHDzIagpGjNEYnbIJu5sNS1A
	 kX97JCitmCQLGVX1X8H7LLCgoDA0mhaJ0KmXmedKGbJRzUcld/va33yAvoxs8NlUl70Xp
	 XLL5x9WZVcn18V4bINFUf2vuLiI+lcAN0Ukr1fjz25oDE6VIax95z2PJh5hL0Ia2IBWiD
	 GCo8q4G3K/QGgNSdsI1TUdbPFlFGrDUukKQGtoCxTJO8Xnh04Sg6jNPl6VQIBRLuBoA==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148289;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=DwWhjX6BkgKv25oidQ8pK0TMTLzXfMgT2hOfj/fYzi8=;
	b=wSVQXe7MIRFhhueJTFa1jBNwhdM9WaDYOMkqPdImkCSjfiU1tTx8TPcioY8LERXUj6aF
	 B/FWGsBs6LnbGo1vCxQ7K0t0iv5/QSHppuObdFaOyg7yvmUW9KFYGTpJ7om4CL8MR4nzV
	 nvCs+7Wmqi+r6Z5/QZ3kLJhPQK00DAo4V9X10M2VLEbxo9t1dIjWTTjUcsmsxT7JKtDDZ
	 n0/Kvi8tICbBIwLqzGeFiKWE5XM+gcwOej2oWM65XMzMLx15RECV2qO04HuKH9DQOoh8N
	 0PSl7/scPloZ7Qg81IbEz8nzNwfNKOBe5w3hM87JE5Jky/dOJSV4AEE/sxMGKu8vhnA==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id DB879606A687
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id CC4FA1F00AEE;
	Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVl-00000009hu2-0jhG;
	Thu, 24 Dec 2026 16:38:09 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 54/85] libtraceevent: Document that duplicate comms are not always caught
Date: Thu, 24 Dec 2026 16:30:46 -0500
Message-ID: <20261224213805.2312680-55-rostedt@goodmis.org>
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

The man page says tep_register_comm() fails with EEXIST if the pid is
already registered, and that tep_override_comm() updates the process name
of a registered pid. Neither is true before the first lookup.

Until a process name is first looked up by pid, or tep_override_comm() is
first called, tep_register_comm() only adds the mapping to a list, with no
check for the pid: registering a pid twice succeeds and keeps both
mappings, which is also what tep_parse_saved_cmdlines() does with a file
that lists a pid twice. The first lookup turns the list into a sorted
array with the duplicates in it; only then does tep_register_comm() return
EEXIST. tep_override_comm() then updates the one entry its search finds,
and the other keeps its name: after registering pid 5 as "a" and "b", a
lookup and an override with "d", pid 5 is found under both "d" and "b".

Callers may depend on the current behaviour, so document it instead of
changing the code.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 Documentation/libtraceevent-commands.txt | 22 ++++++++++++++++++----
 1 file changed, 18 insertions(+), 4 deletions(-)

diff --git a/Documentation/libtraceevent-commands.txt b/Documentation/libtraceevent-commands.txt
index cea3001df888..a11448a476e5 100644
--- a/Documentation/libtraceevent-commands.txt
+++ b/Documentation/libtraceevent-commands.txt
@@ -29,15 +29,28 @@ of the process, instead of its pid. This information can be retrieved from
 tracefs/saved_cmdlines file.
 
 The *tep_register_comm()* function registers a _pid_ / process name mapping.
-If a command with the same _pid_ is already registered, an error is returned.
 The _pid_ argument is the process ID, the _comm_ argument is the process name,
 _tep_ is the event context. The _comm_ is duplicated internally.
 
+Duplicates are not always caught. Until the first lookup of a process name by
+pid (*tep_data_comm_from_pid()*, *tep_is_pid_registered()*, printing an event)
+or the first call of *tep_override_comm()*, the mappings are only added to a
+list, and *tep_register_comm()* does not check whether the _pid_ is already
+registered: it succeeds, and both mappings are kept. That is also the case for
+the mappings added by *tep_parse_saved_cmdlines()*, which uses this function.
+After that first lookup, registering a _pid_ that is already registered fails
+with EEXIST. When a _pid_ was registered more than once before the first
+lookup, which of its process names a lookup by pid returns is not defined, and
+*tep_data_pid_from_comm()* can find the _pid_ under each of them.
+
 The *tep_override_comm()* function registers a _pid_ / process name mapping.
 If a process with the same pid is already registered, the process name string is
-udapted with the new one. The _pid_ argument is the process ID, the _comm_
+updated with the new one. The _pid_ argument is the process ID, the _comm_
 argument is the process name, _tep_ is the event context. The _comm_ is
-duplicated internally.
+duplicated internally. It does not remove duplicates: if the _pid_ was
+registered more than once by *tep_register_comm()* before the first lookup
+(see above), only one of its mappings is updated, and the others keep their
+process names.
 
 The *tep_is_pid_registered()* function checks if a pid has a process name
 mapping registered. The _pid_ argument is the process ID, _tep_ is the event
@@ -64,7 +77,8 @@ RETURN VALUE
 *tep_register_comm()* function returns 0 on success. In case of an error -1 is
 returned and errno is set to indicate the cause of the problem: ENOMEM, if there
 is not enough memory to duplicate the _comm_ or EEXIST if a mapping for this
-_pid_ is already registered.
+_pid_ is already registered and a process name has already been looked up by
+pid (before that, a duplicate _pid_ is not detected and 0 is returned).
 
 *tep_override_comm()* function returns 0 on success. In case of an error -1 is
 returned and errno is set to indicate the cause of the problem: ENOMEM, if there
-- 
2.53.0

