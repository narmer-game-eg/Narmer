extends Node
# Chapter 5 of the PDF: "الفصل الخامس: سيدة المستنقعات (الأدوات والخرائط)".
#
# From the PDF, word for word, the Events line:
# "بعد مقتل (سيخم)، يشدد ملك الشمال الحراسة. يبحث نعرم عن "بيت-حت" في أعماق الدلتا بناءً
# على نصيحة (تيتي). يثبت نعرم حسن نيته بإنقاذ قريتها من جنود الملك الذين يفرضون إتاوات
# باهظة، فتكافئه بأدوات تخفي متطورة (سهام ممنوعة، قنابل دخانية) وخريطة للأنفاق."
#
# From the PDF, word for word, the three exchanges:
# بيت-حت: "أنت لست مجرد رحالة يبحث عن المغامرة. قتلت قائد المرتزقة، والآن تبحث عن خرائط
# العاصمة. من أنت؟"
# نعرم: "رجل يريد إنهاء هذا الظلم، وتوحيد هذه الأرض تحت قانون عادل."
# بيت-حت (تناولته خريطة جلدية قديمة وأنبوب سهام): "الكاهن (خوفو-نخت) يقيم احتفالاً كبيراً
# غداً في معبد الدلتا لجمع التبرعات للحرب ضد الجنوب. خذ هذه الأدوات، وتسلك إلى معبده. إذا
# سقط الكاهن، سيجفّ نبع الذهب الذي يغذي جيش الملك."
#
# INVENTED, because the PDF gives no scene for any of it: the village layout and its houses,
# the reeds and the water, how the levy is collected and how نعرم breaks it, every camera
# angle, every objective line, and how the arrows and the smoke bombs behave as items.
#
# NO VOICE: this chapter has no recordings yet, so its lines are subtitle only.
#
# NOT WIRED YET. world.gd does not add this node, and chapter 4's end still holds the
# objective line. The build is untouched by this file.

const TITLE := "الفصل الخامس: سيدة المستنقعات (الأدوات والخرائط)"

const LINES := [
	["بيت-حت", ["أنت لست مجرد رحالة يبحث عن المغامرة. قتلت قائد المرتزقة، والآن تبحث عن خرائط العاصمة. من أنت؟"]],
	["نعرم", ["رجل يريد إنهاء هذا الظلم، وتوحيد هذه الأرض تحت قانون عادل."]],
	["بيت-حت", [
		"الكاهن (خوفو-نخت) يقيم احتفالاً كبيراً غداً في معبد الدلتا لجمع التبرعات للحرب ضد الجنوب.",
		"خذ هذه الأدوات، وتسلك إلى معبده. إذا سقط الكاهن، سيجفّ نبع الذهب الذي يغذي جيش الملك.",
	]],
]
