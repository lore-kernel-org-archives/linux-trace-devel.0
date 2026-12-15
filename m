Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=185.125.188.121
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1797349079;
	b=YxFxTcwleohUsDfAEVuUGIqlZBgGO0mczA6qxjKIMHcfDeEiXMm3a4iuVM6BroHUpx31
	 xUwPQ4osODcSAqSxN5uucE1WJuHCGSuQMzcBD3QUM+FfPgV3puA2JrTfhGoDXP0MW4Pw0
	 nLnGLMJTVzt9p7aajfzyqhnALsHiba+JPdjYY9ZV485TtpCguJ228s0F9U/o8SpHD2DIz
	 IRDG1Jv3e4irOshwgtFcCwP8daU6JXNvyKB7b/7xtqR33a+4XqbXzM+hzJEHPfhsC9a6i
	 SDrUamM9amycpOXkTiFb5ae/kDX8nWwiJ4f+fknv7N7z/iB4BTirEiF+nurkdYIRrNg==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1797349079;
	h=DMARC-Filter:Received:DKIM-Signature:From:To:Cc:Subject:Date:
	 Message-ID:X-Mailer:MIME-Version:Content-Transfer-Encoding;
	bh=SCBPlsH/ytq+r2uPZWmoYFk9Qr3C/Jw2QOrsEZq9m2Q=;
	b=EzVjVj74LNyIiawTOx6ohnRVk68/bQOeewDGtaHc6Vw8SiMx4noyh929kb+3Sb5CUo0f
	 nfylIhY1avURX0A78AfYrLJCzl14YeJ5vRbKBGKrm7bsqwrWhYldWLGjfUytRmBgM3uQa
	 8tFQAUfT3XM8wEK1bvZwtzRUYQApE8JlNa5ebeGTh/eTFRzaICxNoXqtx8xZAqjhHnkbA
	 83c5/cAqX7rh/MM8mthUSipm6dgf+xdRBkrojqW7yGunNDXHnBWoymyLD+iS7Ils19xSp
	 UaFewVWZdVJtQkXGAbriIc9hj3gU7/WGr7rHWutmZyvQ3AMWEi7IVxWZyZwUtC1jqmA==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=canonical.com;
	spf=pass smtp.mailfrom=canonical.com;
	dkim=pass header.d=canonical.com header.i=@canonical.com header.a=rsa-sha256 header.s=20251003 header.b=emgUtO9l;
	arc=none smtp.remote-ip=185.125.188.121
Received: from smtp-relay-canonical-1.canonical.com (smtp-relay-canonical-1.canonical.com [185.125.188.121])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 7D82B606A321
	for <linux-trace-devel@vger.kernel.org>; Tue, 15 Dec 2026 15:37:58 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org 7D82B606A321
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=reject dis=none) header.from=canonical.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=canonical.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (4096-bit key, unprotected) header.d=canonical.com header.i=@canonical.com header.a=rsa-sha256 header.s=20251003 header.b=emgUtO9l
Received: from openrouter-r.lxd (2.general.fheimes.us.vpn [10.172.66.67])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature RSA-PSS (2048 bits) server-digest SHA256)
	(No client certificate requested)
	by smtp-relay-canonical-1.canonical.com (Postfix) with ESMTPSA id 9A3D43F072;
	Tue, 15 Dec 2026 15:37:49 +0000 (UTC)
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=canonical.com;
	s=20251003; t=1797349070;
	bh=SCBPlsH/ytq+r2uPZWmoYFk9Qr3C/Jw2QOrsEZq9m2Q=;
	h=From:To:Cc:Subject:Date:Message-ID:MIME-Version;
	b=emgUtO9laPKaIpIB1f8cXQenLyUuVVxJy+5q/NWahl3+XLhS7eq5FFhOwwQUbeWgJ
	 yDD4ApX9Fj6YHvz+vt7+M+xVsj/bAy989pawLHhKqrDQod7YV0lDiSzVv10wXNc+3q
	 k/96OX9p0rEdbuOm8a/Qcw+fHIcmD0zQh4GZqX66usBRJ5Loh9EyvU8yTkZMnNP7pS
	 mKDwhYhBf8D0rh1WmpjERax9OJ+eky6mFPL70fGEA2zVAgbc34qdsmPESj8OfuAnTJ
	 delcxNgSV4V1UyR3d92f0lquOrrGtaTnjZ5SgCf4DR7YnakW8YNUPzXL9uQFE/5PPH
	 l+72/1eHaEMzJtJRaupI5g4XeNRQ5Kz/gXufJsRJTE4yFPyqASzY5HEwr2XiV0v4om
	 fnO/OpPxqnr/G8lm1K8F4hhGsC6PxNa/lY5bzWKr6G5Ha/a0K0CNBoCsXBmduATwYZ
	 nEE1IYnmTysh7O89lW+moiCJVVY3tVNZZXirVPigLYxL0cH6GdlPjK3Gna7p/oL+E6
	 djPQlMvW94/50fJGdlTw+vDrKWfxbnM8IxXonY8CMYG3wRk7W12xdj24u/TR9vSWRE
	 tR6iEpDNzdk4edSHh7aX2iSODyyENw0+RT9udkT8o5xwlHUjAVYXmuKdvUufDYK/kH
	 x6jRHJ2R7TuVy3mBM8xp1Dxg=
From: frank.heimes@canonical.com
To: linux-trace-devel@vger.kernel.org
Cc: Steven Rostedt <rostedt@goodmis.org>,
	Benjamin Drung <benjamin.drung@canonical.com>,
	Jamie Dolan <jldolan@us.ibm.com>
Subject: [PATCH] libtracefs utest: Do not require four CPUs in the instance reset test
Date: Tue, 15 Dec 2026 15:37:47 +0000
Message-ID: <20261215153747.478104-1-frank.heimes@canonical.com>
X-Mailer: git-send-email 2.53.0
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

From: Frank Heimes <frank.heimes@canonical.com>

The "instance reset" test writes the CPU mask "0f" to tracing_cpumask.
The kernel rejects a mask with bits set for CPUs that are not possible
(EOVERFLOW), so the test fails on a system with fewer than four possible
CPUs, for example in a VM started with "qemu -smp 2".

The test only needs a mask that differs from the default one to check
that tracefs_instance_reset() restores the default. Use CPU 0 only, which
is valid on every system. As a side effect, the mask is now also checked
on a system with exactly four CPUs, where "0f" is the default mask.

Signed-off-by: Frank Heimes <frank.heimes@canonical.com>
---
Found while testing libtracefs in qemu VMs for the Ubuntu packages (a VM
started with "autopkgtest -- qemu --cpus 2" has two possible CPUs). Details,
including test results: https://bugs.launchpad.net/bugs/2192721

 utest/tracefs-utest.c | 3 ++-
 1 file changed, 2 insertions(+), 1 deletion(-)

diff --git a/utest/tracefs-utest.c b/utest/tracefs-utest.c
index e48232c..615a94f 100644
--- a/utest/tracefs-utest.c
+++ b/utest/tracefs-utest.c
@@ -3123,7 +3123,8 @@ static void test_instance_reset(void)
 						      "schedule:stacktrace") > 0);
 	CU_TEST(tracefs_instance_file_write(instance, "set_ftrace_notrace",
 						      "schedule:stacktrace") > 0);
-	CU_TEST(tracefs_instance_file_write(instance, "tracing_cpumask", "0f") > 0);
+	/* "0f" is rejected if there are fewer than four possible CPUs */
+	CU_TEST(tracefs_instance_file_write(instance, "tracing_cpumask", "1") > 0);
 	CU_TEST(tracefs_event_file_write(instance, "syscalls", "sys_exit_read", "trigger",
 						      "enable_event:kmem:kmalloc:1") > 0);
 	CU_TEST(tracefs_event_file_write(instance, "sched", "sched_switch", "filter",
-- 
2.53.0

