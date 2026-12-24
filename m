Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148289;
	b=I33IXrAHWkrXI03y2mv3934jT4PLSejKnjsGbVU+zdykY4d19VN/GckhZvmOVZYZBCH0
	 zrFhCVL9kwu2A1DaOvCq00uN1OPb/fMg8KrmGz/rxvDFwa+WwdL9VqwXr5ED7W20q/cVv
	 nUDNr8HqsJtY+ylOhtr/ERs1twf/qL4Q2jE+Uod+B8whKGgjHhhCFyZovjZ8SE/ahl/vr
	 idVtXJ6xiKe+OvefT3CDTGV6zy9ZvqI2Obhyue1gsVs3cygAncE2zMRMf5pEFtbN7uiYQ
	 9NlHvsVL1l8JXKEuyeX8lEE1NlGzktnfRKLJflmPb8dWkwppxnQSypRP5GCqm35uKyQ==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148289;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=z/sgtIXJ4/0p9gsxB5rgDSnkl1WUbUZ45t6KmZpDOaw=;
	b=M50cip8FZk26TJvKNIVJnlv31XpEET6QR8WH94W+z+6Ho8I+rALrnZdAxWloo7mFbNRp
	 QICEau2833R11ZJKzzRNg8bjYUE73zPGCnvCvlXOt2aQjWkvlRyunIrI9nxbm+nXWd/QW
	 fATJdyt6vGBuw1OU++w/+X2V+cheTJrzbAvf8mbupL/1aavZHbMxPlP3EDFU8ieHEvKSm
	 NGJPm5TDRU+d5pRtoxs9HH4PbKiW17HxLaEtHl5tGqPvg4POb6w3PMfj5UZ7wCEUmDkMi
	 5KcWWbYmDzGUowxyID6Pu3lW/1+IEJC6nIusyrO8DhcEM+ZAMveZWfET+MDDFyQDQhg==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 2ACB9606A685
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id D8F4A1F00AEC;
	Thu, 24 Dec 2026 21:38:08 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVk-00000009hrL-0vH0;
	Thu, 24 Dec 2026 16:38:08 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 19/85] libtraceevent: Update the list of tep_list_events() when events are added
Date: Thu, 24 Dec 2026 16:30:11 -0500
Message-ID: <20261224213805.2312680-20-rostedt@goodmis.org>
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

tep_list_events() keeps the sorted array it returns in the handle and
reuses it on the next call. But the array is not updated when events
are added to the handle afterwards: asking for the same order again
returns the old list without the new events, and asking for another
order sorts the old array with the new number of events, past its end
(over its NULL terminator and beyond).

Free the kept array when an event is added, so that the next call of
tep_list_events() creates it again. The unit test that adds an event
after listing the events gets a list without it, cut short by the NULL
that was sorted into it.

Fixes: 6582b0aea1cc ("tools/events: Add files to create libtraceevent.a")
Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 src/event-parse.c | 4 ++++
 1 file changed, 4 insertions(+)

diff --git a/src/event-parse.c b/src/event-parse.c
index e1e4ab5dd9a3..88f36d79f6cc 100644
--- a/src/event-parse.c
+++ b/src/event-parse.c
@@ -1346,6 +1346,10 @@ static int add_event(struct tep_handle *tep, struct tep_event *event)
 	tep->events[i] = event;
 	tep->nr_events++;
 
+	/* The sorted list of tep_list_events() is now out of date */
+	free(tep->sort_events);
+	tep->sort_events = NULL;
+
 	event->tep = tep;
 
 	return 0;
-- 
2.53.0

