import { createClient } from "npm:@supabase/supabase-js@2.119.2";

const SUPABASE_URL = Deno.env.get("SUPABASE_URL") ?? "";
const SECRET_KEYS = (() => { try { return JSON.parse(Deno.env.get("SUPABASE_SECRET_KEYS") ?? "{}"); } catch { return {}; } })();
const DB_SECRET = SECRET_KEYS.default || Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") || "";
const GEMINI_API_KEY = Deno.env.get("GEMINI_API_KEY") ?? "";
const db = createClient(SUPABASE_URL, DB_SECRET, { auth: { persistSession: false, autoRefreshToken: false } });
const PROJECT_CODE = "TECNO_GRADE_5_MASTER";
const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "content-type, apikey",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Cache-Control": "no-store",
};
const json = (body: unknown, status = 200) => new Response(JSON.stringify(body), {
  status, headers: { ...corsHeaders, "Content-Type": "application/json" },
});
const enc = new TextEncoder();

async function sha256(value: string): Promise<string> {
  const hash = await crypto.subtle.digest("SHA-256", enc.encode(value));
  return [...new Uint8Array(hash)].map((v) => v.toString(16).padStart(2, "0")).join("");
}

async function isLicensed(body: Record<string, unknown>): Promise<boolean> {
  const project = String(body.project_code ?? "").trim().toUpperCase();
  const device = String(body.device_id ?? "").trim();
  const installationToken = String(body.installation_token ?? "").trim();
  if (project !== PROJECT_CODE || device.length < 8 || installationToken.length < 24) return false;
  const tokenHash = await sha256(installationToken);
  const { data: request, error: requestError } = await db.from("tul_activation_requests")
    .select("id,installation_token_hash,license_id")
    .eq("project_code", PROJECT_CODE).eq("device_id", device).maybeSingle();
  if (requestError || !request || request.installation_token_hash !== tokenHash || !request.license_id) return false;
  const { data: license, error: licenseError } = await db.from("tul_licenses")
    .select("status,expires_at").eq("id", request.license_id).maybeSingle();
  if (licenseError || !license || license.status !== "ACTIVE") return false;
  if (license.expires_at && Date.parse(license.expires_at) <= Date.now()) return false;
  return true;
}

function parseGeminiJson(text: string): Record<string, unknown> {
  const value = JSON.parse(text.trim());
  if (!value || typeof value !== "object" || Array.isArray(value)) throw new Error("AI response format is invalid.");
  return value as Record<string, unknown>;
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json({ ok: false, message: "POST required." }, 405);
  if (!SUPABASE_URL || !DB_SECRET) return json({ ok: false, message: "Secure server database configuration is missing." }, 503);
  if (!GEMINI_API_KEY) return json({ ok: false, message: "Gemini API key is not configured on the TECNO server yet." }, 503);

  let body: Record<string, unknown>;
  try {
    const raw = await req.text();
    if (raw.length > 16000) return json({ ok: false, message: "Request is too large." }, 413);
    body = JSON.parse(raw || "{}");
  } catch { return json({ ok: false, message: "Invalid JSON." }, 400); }

  try {
    if (!(await isLicensed(body))) {
      return json({ ok: false, status: "LICENSE_REQUIRED", message: "මෙම AI පහසුකම භාවිතයට පෙර TECNO License Manager වෙතින් license එක approve කරවාගන්න." }, 403);
    }
    const deviceId = String(body.device_id);
    const rateKey = await sha256("grade5-ai:" + deviceId);
    const { data: allowed, error: rateError } = await db.rpc("tul_consume_rate_limit", {
      p_key_hash: rateKey, p_max_hits: 30, p_window_seconds: 60,
    });
    if (rateError) return json({ ok: false, message: "AI request protection is temporarily unavailable." }, 503);
    if (allowed !== true) return json({ ok: false, message: "AI request සීමාව ඉක්මවා ඇත. විනාඩියකින් නැවත උත්සාහ කරන්න." }, 429);

    const action = String(body.action ?? "");
    const requestedModel = String(body.model ?? "gemini-3.5-flash-lite");
    const model = ["gemini-3.5-flash-lite", "gemini-3.8-flash"].includes(requestedModel)
      ? requestedModel : "gemini-3.5-flash-lite";
    let prompt = "";

    if (action === "generate_question") {
      const subject = String(body.subject ?? "ගණිතය").slice(0, 80);
      const topic = String(body.topic ?? "සාමාන්‍ය පුහුණුව").slice(0, 180);
      const difficulty = String(body.difficulty ?? "මධ්‍යම").slice(0, 40);
      prompt = [
        "ඔබ ශ්‍රී ලංකාවේ 5 ශ්‍රේණි ශිෂ්‍යත්ව විභාගයට සූදානම් කරන පළපුරුදු සිංහල ගුරුවරයෙකි.",
        "සම්පූර්ණයෙන්ම සිංහල භාෂාවෙන්, වයසට ගැළපෙන, එක් නිවැරදි පිළිතුරක් ඇති MCQ ප්‍රශ්නයක් සාදන්න.",
        "නිල විෂය නිර්දේශයෙන් පිටත කරුණු නොසාදන්න; සැකයක් ඇත්නම් මූලික දැනුමට සීමා වන්න.",
        "JSON object එකක් පමණක් දෙන්න. keys: question (string), options (array of exactly 4 strings), answer (string matching one option), correct_index (integer 0-3), explanation (simple Sinhala string), tip (short Sinhala string).",
        "විෂය: " + subject, "මාතෘකාව: " + topic, "අපහසුතා මට්ටම: " + difficulty,
      ].join("\n");
    } else if (action === "explain_answer") {
      const question = String(body.question ?? "").slice(0, 4000);
      const studentAnswer = String(body.student_answer ?? "").slice(0, 1000);
      if (!question || !studentAnswer) return json({ ok: false, message: "ප්‍රශ්නය සහ ශිෂ්‍ය පිළිතුර අවශ්‍යයි." }, 400);
      prompt = [
        "ඔබ ශ්‍රී ලංකාවේ 5 ශ්‍රේණි ශිෂ්‍යත්වයට උගන්වන සිංහල ගුරුවරයෙකි.",
        "ප්‍රශ්නය සහ ශිෂ්‍යයාගේ පිළිතුර පරීක්ෂා කර නිවැරදි පිළිතුර සහ දරුවෙකුට තේරෙන සරල පියවරෙන් පියවර පැහැදිලි කිරීමක් දෙන්න.",
        "JSON object එකක් පමණක් දෙන්න. keys: correct_answer (string), is_correct (boolean), explanation (string), steps (string), tip (string).",
        "ප්‍රශ්නය: " + question, "ශිෂ්‍ය පිළිතුර: " + studentAnswer,
      ].join("\n");
    } else if (action === "teach_lesson") {
      const subject = String(body.subject ?? "").slice(0, 100);
      const lessonTitle = String(body.lesson_title ?? "").slice(0, 160);
      const learnerQuestion = String(body.learner_question ?? "").slice(0, 1200);
      const lessonContext = body.lesson_context && typeof body.lesson_context === "object"
        ? JSON.stringify(body.lesson_context).slice(0, 9000) : "{}";
      if (!subject || !lessonTitle) return json({ ok: false, message: "විෂය සහ පාඩමේ නම අවශ්‍යයි." }, 400);
      prompt = [
        "ඔබ ශ්‍රී ලංකාවේ 5 ශ්‍රේණියේ දරුවන්ට සිංහලෙන් උගන්වන ඉවසිලිවන්ත, මිත්‍රශීලී AI ගුරුවරයෙකි.",
        "පහත දී ඇති පාඩම් සන්දර්භය පමණක් මූලික කරගෙන දරුවාට වයසට ගැළපෙන සරල සිංහලෙන් උගන්වන්න.",
        "සන්දර්භයේ නැති නිල විෂය කරුණු, පාඩම් අංක හෝ පෙළපොත් පිටු අනුමාන කර නොකියන්න. තොරතුරු ප්‍රමාණවත් නැත්නම් එය පැහැදිලිව කියන්න.",
        "පියවරෙන් පියවර පැහැදිලි කිරීමක්, දෛනික ජීවිතයෙන් සරල උදාහරණ 2ක්, දරුවාට කළ හැකි කෙටි ක්‍රියාකාරකමක් සහ එක් තේරුම්ගැනීමේ ප්‍රශ්නයක් සකස් කරන්න.",
        "JSON object එකක් පමණක් දෙන්න. keys: simple_explanation (string), examples (array of strings), activity (string), check_question (string), answer_explanation (string), encouragement (string).",
        "විෂය: " + subject,
        "පාඩම: " + lessonTitle,
        "දරුවාගේ ප්‍රශ්නය: " + (learnerQuestion || "මෙම පාඩම මුල සිට සරලව උගන්වන්න."),
        "පාඩම් සන්දර්භය: " + lessonContext,
      ].join("\\n");
    } else {
      return json({ ok: false, message: "Unknown AI action." }, 400);
    }

    const response = await fetch(
      "https://generativelanguage.googleapis.com/v1beta/models/" + model + ":generateContent",
      {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          "x-goog-api-key": GEMINI_API_KEY,
        },
        body: JSON.stringify({
          contents: [{ role: "user", parts: [{ text: prompt }] }],
          generationConfig: { temperature: 0.45, responseMimeType: "application/json" },
        }),
      },
    );
    const rawProviderResponse = await response.text();
    let result: Record<string, any> = {};
    try {
      result = rawProviderResponse ? JSON.parse(rawProviderResponse) : {};
    } catch {
      result = {};
    }
    if (!response.ok) {
      const providerMessage = String(result?.error?.message ?? "");
      const providerStatus = String(result?.error?.status ?? "");
      console.error("Gemini request failed", JSON.stringify({
        httpStatus: response.status,
        model,
        providerStatus,
        providerMessage: providerMessage.slice(0, 240),
      }));
      if (response.status === 404) {
        return json({
          ok: false,
          code: "GEMINI_MODEL_UNAVAILABLE",
          message: "තෝරාගත් Gemini model එක මෙම API project එකට ලබාගත නොහැක. නව Gemini model එකකට මාරු කර නැවත උත්සාහ කරන්න.",
        }, 502);
      }
      if (response.status === 401 || response.status === 403) {
        return json({
          ok: false,
          code: "GEMINI_ACCESS_DENIED",
          message: "Gemini API key හෝ Google AI project access අවසරය පරීක්ෂා කරන්න.",
        }, 502);
      }
      if (response.status === 429) {
        return json({
          ok: false,
          code: "GEMINI_RATE_LIMITED",
          message: "Gemini AI සේවාව තාවකාලිකව කාර්යබහුලයි හෝ භාවිත සීමාව ඉක්මවා ඇත. පසුව උත්සාහ කරන්න.",
        }, 429);
      }
      return json({
        ok: false,
        code: "GEMINI_PROVIDER_ERROR",
        message: "Gemini AI server එකෙන් HTTP " + response.status + " දෝෂයක් ලැබුණි.",
      }, 502);
    }
    const responseText = result?.candidates?.[0]?.content?.parts?.map((part: { text?: string }) => part.text ?? "").join("") ?? "";
    if (!responseText) return json({ ok: false, message: "AI ප්‍රතිචාරය හිස්ය. නැවත උත්සාහ කරන්න." }, 502);
    return json({ ok: true, model, result: parseGeminiJson(responseText) });
  } catch (error) {
    console.error("Grade 5 AI function error", error instanceof Error ? error.message : "unknown");
    return json({ ok: false, message: "AI ඉල්ලීම සකස් කිරීමේදී දෝෂයක් ඇති විය." }, 500);
  }
});
