Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=148.163.156.1
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1796415102;
	b=Nr7XSueeOR/T4w2WeaGmb+12irQzqgj3g0+lGWZYNe6onoEqKgDSnMYEhyX4vko4MKp2
	 BAoM4rPeHoCQKGrsmrfBMYexB0uDaMv8I8A9y8TeiXuz2kv4v6jvG+wgg+qkNr5CREh8I
	 HUzpPhy8fNIq5PTT9IaFDSViAPiUHY/ZQIOweEKahq23CXxTG+pll/oc50ZRxUd9u+4AR
	 ltDxpzcvYRyappInhh8X2J1YlQC23FyZnAlv4Qr6hW3WKLDwaSXatYYKuPhIaP8OhVblv
	 g1lDu1iLrwFx8hMOJilxCvvYVw+nUWoNF+CxUGww5/uCuzOmkLpkFI9BhEHpQ1PcaBQ==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1796415102;
	h=DMARC-Filter:Received:DKIM-Signature:Received:Received:Received:
	 Received:Received:Received:Received:From:To:Cc:Subject:Date:
	 Message-ID:X-Mailer:MIME-Version:Content-Transfer-Encoding:
	 X-TM-AS-GCONF:X-Proofpoint-Spam-Details-Enc:X-Proofpoint-ORIG-GUID:
	 X-Proofpoint-Spam-Info:X-Proofpoint-GUID:X-Authority-Analysis:
	 X-Proofpoint-Virus-Version:X-Proofpoint-Spam-Details;
	bh=TPIqQCA3hvnsPYGLzU0NKtzEZuWopVusUiqtLQlnCUc=;
	b=Dh4/8aR00hnErv/gGvCF9zfbd+NGg16sgwpes/a0TK5pE/PwTzk4Md/sOsW+TKaTFu67
	 UGLUqBW/fUx4m1ZlSbF7KPSd1M6Mf20KogSsWiLZKe3au5r5hhPoK0y3yW79MKxL8SZXB
	 JGa/SUI5Jzep+v9rZc1p1gxUHwVhmSa5kJ1dG8gyoo7dSzc12tnplMVG06+/vtIAsyS20
	 lWl5uIyD/Nj7phUPAb/fmqpHvrXsGfQ2F5boXc/o2UYkvuzrG98DPC8yffQs185IYeoRu
	 yTFh6utlRhubBoJ3tZnliyU7PB9yxr2bUPwJT2wAVth0fVtydFgrdOklmqg56sbyF2w==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=linux.ibm.com;
	spf=pass smtp.mailfrom=linux.ibm.com;
	dkim=pass header.d=ibm.com header.i=@ibm.com header.a=rsa-sha256 header.s=pp1 header.b=Ga2oKptb;
	arc=none smtp.remote-ip=148.163.156.1
Received: from mx0a-001b2d01.pphosted.com (mx0a-001b2d01.pphosted.com [148.163.156.1])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id E53AA606A322
	for <linux-trace-devel@vger.kernel.org>; Fri,  4 Dec 2026 20:11:41 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org E53AA606A322
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=none dis=none) header.from=linux.ibm.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=linux.ibm.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (2048-bit key, unprotected) header.d=ibm.com header.i=@ibm.com header.a=rsa-sha256 header.s=pp1 header.b=Ga2oKptb
Received: from pps.filterd (m0360083.ppops.net [127.0.0.1])
	by mx0a-001b2d01.pphosted.com (8.18.1.11/8.18.1.11) with ESMTP id 6B4K5I6S3202230;
	Fri, 4 Dec 2026 20:11:39 GMT
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=ibm.com; h=cc
	:content-transfer-encoding:date:from:message-id:mime-version
	:subject:to; s=pp1; bh=TPIqQCA3hvnsPYGLzU0NKtzEZuWopVusUiqtLQlnC
	Uc=; b=Ga2oKptbd9zK0ol8oHaoUxbugiiT4tLU/hkVm8tZjBlrPH8LY7a1YSg9C
	eaqX1kc+2LyzpKAn/UZTZMaEIGG9Y+CL+cmHzoBcAG6NlGIhqjD6i72ZbVABnzs1
	5VNMHTmi7LDzLWZy22QMQwjeGo91vBfIyJf3UmwfbcK/l2Gy6nRYJ/VxQDFq63jI
	3exwRW0tyLFdKDmqI/+X7Cf2fnRDXARXnYkitHUBwrQfCBgBuGZjMQ5fFAgaRSko
	NDbgXI/R6pgoTpA9Cnbx2OOviTlXypiOtYiPfOrcacfWar/0+9mUg66Xs3CLrifZ
	HUIJkPtjMzLYSvpJqDQcIX1EaoBcg==
Received: from ppma23.wdc07v.mail.ibm.com (5d.69.3da9.ip4.static.sl-reverse.com [169.61.105.93])
	by mx0a-001b2d01.pphosted.com (PPS) with ESMTPS id 4jc48800n2-1
	(version=TLSv1.3 cipher=TLS_AES_256_GCM_SHA384 bits=256 verify=NOT);
	Fri, 04 Dec 2026 20:11:39 +0000 (GMT)
Received: from pps.filterd (ppma23.wdc07v.mail.ibm.com [127.0.0.1])
	by ppma23.wdc07v.mail.ibm.com (8.18.1.11/8.18.1.11) with ESMTP id 6B4I8We13597181;
	Fri, 4 Dec 2026 20:11:38 GMT
Received: from smtprelay06.dal12v.mail.ibm.com ([172.16.1.8])
	by ppma23.wdc07v.mail.ibm.com (PPS) with ESMTPS id 4jbnggkj9q-1
	(version=TLSv1.2 cipher=ECDHE-RSA-AES256-GCM-SHA384 bits=256 verify=NOT);
	Fri, 04 Dec 2026 20:11:38 +0000 (GMT)
Received: from smtpav03.wdc07v.mail.ibm.com (smtpav03.wdc07v.mail.ibm.com [10.39.53.230])
	by smtprelay06.dal12v.mail.ibm.com (8.14.9/8.14.9/NCO v10.0) with ESMTP id 6B4KBaZv55705928
	(version=TLSv1/SSLv3 cipher=DHE-RSA-AES256-GCM-SHA384 bits=256 verify=OK);
	Fri, 4 Dec 2026 20:11:37 GMT
Received: from smtpav03.wdc07v.mail.ibm.com (unknown [127.0.0.1])
	by IMSVA (Postfix) with ESMTP id D804F58054;
	Fri,  4 Dec 2026 20:11:36 +0000 (GMT)
Received: from smtpav03.wdc07v.mail.ibm.com (unknown [127.0.0.1])
	by IMSVA (Postfix) with ESMTP id 778875805C;
	Fri,  4 Dec 2026 20:11:36 +0000 (GMT)
Received: from wspoon5.. (unknown [9.5.7.39])
	by smtpav03.wdc07v.mail.ibm.com (Postfix) with ESMTP;
	Fri,  4 Dec 2026 20:11:36 +0000 (GMT)
From: Jamie Dolan <jldolan@linux.ibm.com>
To: linux-trace-devel@vger.kernel.org
Cc: frank.heimes@canonical.com, Jamie Dolan <jldolan@linux.ibm.com>
Subject: [PATCH] libtracefs utest: Limit trace cpu read test to available sub-buffers
Date: Fri,  4 Dec 2026 20:11:54 +0000
Message-ID: <20261204201154.141569-1-jldolan@linux.ibm.com>
X-Mailer: git-send-email 2.43.0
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
X-TM-AS-GCONF: 00
X-Proofpoint-Spam-Details-Enc: AW1haW4tMjYxMjA0MDA4MCBTYWx0ZWRfX3dXC4rDLCVq7
 i1TXcvfuYR2hw8dXwX7TNs6Wybrjnm03VGZEjMAT0pLnPaTulinolf2N/7SB1gPqIMfhdaXUprJ
 wzGFv9YDvHH1r36+YOQJoFkc2eyiwE76sRVP4xr3kURafk6uPP553Hh64mfgKFGdywWflElsNCE
 dJTBWQ4KjknR2eTeVwz6cMJUYP3Xm6OFpPs93sf0qaL8duoJA6KwpeB4usCkhed7j2EtVFkmgyO
 PnFw5S5NvtkZRbs5lR0D6YMIDpNiBwbn4MYcZplf3iKaZEbKotMfeZH24bYr+wV8FoSyi0UGdR8
 ghIHBypUyX+VDoqnVc6gX2gLH2wSVL0OnuHRaqoYSCFV7PAjojYt5Uu8/U/W1H7h4ClAMayR3DR
 S5IAcag2isDESTLFAJ/eJ2xT/R5D0WYZDGoOJGZb10toRZhg75VDNSjCJ5Q1uN6c7GRm17vTL6+
 tgSGSDqRF/2buTzH8dw==
X-Proofpoint-ORIG-GUID: mVRp9o-KVWcit7AIdXK6R2aIUQ8HEUC5
X-Proofpoint-Spam-Info: AW1haW4tMjYxMjA0MDA4MCBTYWx0ZWRfXzNptvjFwknh0
 dA4ivTHET2uR7Jxi+ftvePVSGpKXpxxcSIbLT8qlmHgUlmhAA4jv7yQLl8x3zWu3vgUYvCvIEcu
 QgOAuLjk4RRt3wKiP5I/EvvNKl+UIxs=
X-Proofpoint-GUID: mVRp9o-KVWcit7AIdXK6R2aIUQ8HEUC5
X-Authority-Analysis: v=2.4 cv=ULVIjyfy c=1 sm=1 tr=0 ts=6b131e7b cx=c_pps
 a=3Bg1Hr4SwmMryq2xdFQyZA==:117 a=3Bg1Hr4SwmMryq2xdFQyZA==:17
 a=pUM-KoujPXoA:10 a=VkNPw1HP01LnGYTKEx00:22 a=RnoormkPH1_aCDwRdu11:22
 a=iQ6ETzBq9ecOQQE5vZCe:22 a=VwQbUJbxAAAA:8 a=danhDmx_AAAA:8 a=VnNF1IyMAAAA:8
 a=8L8f7ZTrHjdV0rYyRzIA:9
X-Proofpoint-Virus-Version: vendor=baseguard
 engine=ICAP:2.0.293,Aquarius:18.0.1176,Hydra:6.1.138,FMLib:17.12.100.49
 definitions=2026-12-04_04,2026-12-03_04,2025-10-01_01
X-Proofpoint-Spam-Details: rule=outbound_notspam policy=outbound score=0
 priorityscore=1501 malwarescore=0 adultscore=0 phishscore=0 spamscore=0
 lowpriorityscore=0 clxscore=1015 impostorscore=0 suspectscore=0 bulkscore=0
 classifier=typeunknown authscore=0 authtc= authcc= route=outbound adjust=0
 reason=mlx scancount=1 engine=8.22.0-2612040000 definitions=main-2612040080

Commit 65f629e ("libtracefs utest: Do not test more events than 
what the ring buffer can hold") added a check to limit the number 
of events generated during the "trace cpu read" test.

However, on architectures with larger page sizes, such as ppc64el
with a 64K PAGE_SIZE, the ring buffer may contain fewer than 50
sub-buffers. This can cause the buffer to overflow and the test to 
read fewer events than expected.

Use data.nr_subbufs to limit the number of events generated when 
50 or fewer sub-buffers are available.

This follows the approach suggested by Adrien Nader and Steven 
Rostedt in the upstream Bugzilla discussion, which was
subsequently tested successfully on arm64 and ppc64el.

Fixes: 65f629e0933b ("libtracefs utest: Do not test more events than what the ring buffer can hold")
Link: https://bugzilla.kernel.org/show_bug.cgi?id=219358
Bug-Ubuntu: https://launchpad.net/bugs/2062119
Signed-off-by: Jamie Dolan <jldolan@linux.ibm.com>
---
 utest/tracefs-utest.c | 11 +----------
 1 file changed, 1 insertion(+), 10 deletions(-)

diff --git a/utest/tracefs-utest.c b/utest/tracefs-utest.c
index e48232c..2eb4897 100644
--- a/utest/tracefs-utest.c
+++ b/utest/tracefs-utest.c
@@ -1271,8 +1271,6 @@ static void test_cpu_read(struct test_cpu_data *data, int expect)
 static void test_instance_trace_cpu_read(struct tracefs_instance *instance, bool map)
 {
 	struct test_cpu_data data;
-	size_t buffer_size;
-	int big_num = 50;
 
 	if (setup_trace_cpu(instance, &data, true, map))
 		return;
@@ -1281,14 +1279,7 @@ static void test_instance_trace_cpu_read(struct tracefs_instance *instance, bool
 	test_cpu_read(&data, data.events_per_buf / 2);
 	test_cpu_read(&data, data.events_per_buf);
 	test_cpu_read(&data, data.events_per_buf + 1);
-
-	buffer_size = tracefs_instance_get_buffer_size(instance, 0) * 1024;
-	if (data.events_per_buf * big_num > (buffer_size - data.events_per_buf)) {
-		big_num = (buffer_size / data.events_per_buf);
-		big_num -= data.events_per_buf * 2;
-		CU_TEST(big_num > 0);
-	}
-	test_cpu_read(&data, data.events_per_buf * big_num);
+	test_cpu_read(&data, data.events_per_buf * (50 < data.nr_subbufs ? 50 : data.nr_subbufs - 1));
 
 	shutdown_trace_cpu(&data);
 }
-- 
2.43.0

