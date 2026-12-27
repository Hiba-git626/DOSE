package com.example.dose.service;

/** Confirmation email in Arabic, French or English. */
public final class GuardianEmailContent {
    private static final String CONTACT = "smileandcompany.pro@gmail.com";

    private GuardianEmailContent() {}

    public record Message(String subject, String text, String html) {}

    public static String link(String baseUrl, String token, String lang) {
        return baseUrl.replaceAll("/+$", "") + "/guardian.html?token=" + token + "&lang=" + normalizeLang(lang);
    }

    /** Compatibility overload for callers that do not yet provide the teenager's nickname. */
    public static Message build(String lang, String link, int validDays) {
        return build(lang, link, validDays, "DOSE");
    }

    public static Message build(String lang, String link, int validDays, String pseudonym) {
        String locale = normalizeLang(lang);
        String name = pseudonym == null || pseudonym.isBlank() ? "DOSE" : pseudonym.trim();
        String subject;
        String intro;
        String action;
        String activityPrivacy;
        String validity;
        String ignore;
        String button;
        String signature;
        switch (locale) {
            case "ar" -> {
                subject = "DOSE: تأكيد أحد الوالدين أو وليّ الأمر";
                intro = "مرحبًا،\n\nسجّل طفلك في DOSE باسم مستعار " + name + ". يساعد DOSE المراهقين على بناء عادات صحية للفم والأسنان. النتيجة ليست تشخيصًا، ولا يشخّص التطبيق أي حالة.";
                action = "يرجى قراءة المعلومات والإجابة بالموافقة أو الرفض من خلال الرابط التالي:";
                activityPrivacy = "لن تُرسل إجابات الاستبيان أو بيانات العادات إلى التطبيق قبل تأكيدك.";
                validity = "هذا الرابط شخصي ويُستخدم مرة واحدة، وصالح لمدة " + validDays + (validDays == 1 ? " يوم." : " أيام.") + " لا تشاركه.";
                ignore = "إذا لم تطلب هذا، فتجاهل الرسالة. للأسئلة: " + CONTACT;
                button = "فتح صفحة الموافقة";
                signature = "فريق DOSE";
            }
            case "en" -> {
                subject = "DOSE: parent or guardian confirmation";
                intro = "Hello,\n\nYour child signed up for DOSE under the nickname " + name + ". DOSE helps teenagers build healthy oral-care habits. The score is not a diagnosis and the app does not diagnose any condition.";
                action = "Please read the information and accept or decline using this link:";
                activityPrivacy = "No quiz answers or habit-tracking data will be sent to the app until you confirm.";
                validity = "This personal link is single-use and valid for " + validDays + (validDays == 1 ? " day." : " days.") + " Do not share it.";
                ignore = "If you did not request this, ignore this email. Questions? Write to " + CONTACT;
                button = "Open the consent page";
                signature = "The DOSE team";
            }
            default -> {
                subject = "DOSE : confirmation d'un parent ou tuteur";
                intro = "Bonjour,\n\nVotre enfant s’est inscrit à DOSE sous le pseudo " + name + ". DOSE aide les adolescents à adopter de bonnes habitudes bucco-dentaires. Le score n’est pas un diagnostic et l’application ne pose aucun diagnostic.";
                action = "Veuillez lire les informations et accepter ou refuser à l’aide de ce lien :";
                activityPrivacy = "Aucune réponse au questionnaire ni donnée de suivi des habitudes ne sera envoyée à l’application avant votre confirmation.";
                validity = "Ce lien personnel est à usage unique et valable " + validDays + (validDays == 1 ? " jour." : " jours.") + " Ne le partagez pas.";
                ignore = "Si vous n’êtes pas à l’origine de cette demande, ignorez cet e-mail. Questions ? Écrivez à " + CONTACT;
                button = "Ouvrir la page de consentement";
                signature = "L’équipe DOSE";
            }
        }
        String text = intro + "\n\n" + activityPrivacy + "\n\n" + action + "\n" + link + "\n\n" + validity + "\n" + ignore + "\n\n" + signature;
        String dir = locale.equals("ar") ? "rtl" : "ltr";
        String html = "<!doctype html><html lang=\"" + locale + "\" dir=\"" + dir + "\"><body style=\"margin:0;padding:24px;background:#f9f8f4;font-family:Arial,Tahoma,sans-serif;color:#01242b;line-height:1.65\">"
                + "<main style=\"max-width:540px;margin:0 auto\"><p style=\"font-size:21px;font-weight:bold\">DOSE</p>"
                + paragraphs(intro) + "<p>" + escape(activityPrivacy) + "</p><p>" + escape(action) + "</p>"
                + "<p><a href=\"" + escape(link) + "\" style=\"display:inline-block;background:#01242b;color:#fff;text-decoration:none;padding:14px 24px;border-radius:999px;font-weight:bold\">" + escape(button) + "</a></p>"
                + "<p style=\"font-size:14px;color:#3d5f64\">" + escape(validity) + "<br>" + escape(ignore) + "</p><p>" + escape(signature) + "</p></main></body></html>";
        return new Message(subject, text, html);
    }

    private static String normalizeLang(String lang) {
        return "ar".equals(lang) || "en".equals(lang) ? lang : "fr";
    }

    private static String paragraphs(String block) {
        StringBuilder sb = new StringBuilder();
        for (String part : block.split("\n\n")) sb.append("<p>").append(escape(part)).append("</p>");
        return sb.toString();
    }

    private static String escape(String value) {
        return value.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                .replace("\"", "&quot;").replace("'", "&#39;");
    }
}
