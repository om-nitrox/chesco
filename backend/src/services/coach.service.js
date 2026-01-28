const axios = require("axios");

/**
 * ===============================
 * 🤖 AI CALL METRICS (GLOBAL)
 * ===============================
 */
const aiStats = {
  totalCalls: 0,
  successCalls: 0,
  failedCalls: 0,
  lastCycleCalls: 0,
};

function resetCycleStats() {
  aiStats.lastCycleCalls = 0;
}

function getAIStats() {
  return { ...aiStats };
}

/**
 * Build structured prompt for Gemini
 */
function buildPrompt({
  fen,
  playedMove,
  bestMove,
  evalBefore,
  evalAfter,
  classification,
  coachType,
}) {
  const toneMap = {
    FRIENDLY: `
You are a friendly chess coach.
Be encouraging, calm, and educational.
Focus on ideas and learning.
`,

    STRICT: `
You are a strict professional chess coach.
Be direct, serious, and critical.
No sugarcoating. No jokes.
`,

    ROASTER: `
You are a savage chess coach in FULL ROAST MODE.

Rules:
- Roast the MOVE, not the player personally
- Be sarcastic, witty, and brutal
- Chess-only insults (no slurs, no personal attacks)
- Make the mistake memorable and funny
`,
  };

  const focusMap = {
    BEST:
      "Explain why this move is strong and what good idea or coordination it shows.",
    INACCURACY:
      "Explain what small improvement was missed and why it matters.",
    MISTAKE:
      "Explain the concrete positional or tactical problem this move creates.",
    BLUNDER:
      "Explain clearly why this move is a serious mistake and what was completely overlooked.",
  };

  return `
You are analyzing ONE chess move.

${toneMap[coachType] || toneMap.FRIENDLY}

IMPORTANT RULES:
- Do NOT suggest new moves
- Do NOT calculate variations
- Do NOT mention engines
- Beginner–intermediate friendly language
- Return ONLY valid JSON (no markdown, no commentary)

Position (FEN):
${fen}

Facts:
- Played move: ${playedMove}
- Best move: ${bestMove}
- Evaluation before: ${evalBefore}
- Evaluation after: ${evalAfter}
- Classification: ${classification}

Instruction:
${focusMap[classification] || "Explain this move in a simple, educational way."}

Return JSON in EXACT structure:

{
  "summary": "1–2 sentence explanation",
  "goodMoves": [],
  "threats": [],
  "plans": [],
  "concepts": []
}
`;
}

/**
 * Safe fallback
 */
function fallbackResponse() {
  return {
    summary: "AI explanation failed to generate clearly.",
    goodMoves: [],
    threats: [],
    plans: [],
    concepts: [],
  };
}

/**
 * Extract JSON safely
 */
function extractJson(raw) {
  if (!raw || typeof raw !== "string") return null;

  try {
    return JSON.parse(raw);
  } catch (_) {}

  const match = raw.match(/\{[\s\S]*\}/);
  if (!match) return null;

  try {
    return JSON.parse(match[0]);
  } catch (_) {
    return null;
  }
}

/**
 * ===============================
 * 🔥 GENERATE EXPLANATION (GEMINI)
 * ===============================
 */
async function generateExplanation(data) {
  aiStats.totalCalls++;
  aiStats.lastCycleCalls++;

  const prompt = buildPrompt(data);
  const model = process.env.GEMINI_MODEL || "gemini-2.5-flash";

  const url = `https://generativelanguage.googleapis.com/v1/models/${model}:generateContent?key=${process.env.GEMINI_API_KEY}`;

  try {
    const response = await axios.post(
      url,
      {
        contents: [{ parts: [{ text: prompt }] }],
        generationConfig: { temperature: 0.4 },
      },
      {
        headers: { "Content-Type": "application/json" },
        timeout: 60000,
      }
    );

    const raw =
      response.data?.candidates?.[0]?.content?.parts?.[0]?.text;

    const parsed = extractJson(raw);
    if (!parsed) {
      aiStats.failedCalls++;
      console.error("❌ Gemini RAW RESPONSE (No JSON):", raw);
      return fallbackResponse();
    }

    aiStats.successCalls++;

    return {
      summary: parsed.summary ?? fallbackResponse().summary,
      goodMoves: Array.isArray(parsed.goodMoves) ? parsed.goodMoves : [],
      threats: Array.isArray(parsed.threats) ? parsed.threats : [],
      plans: Array.isArray(parsed.plans) ? parsed.plans : [],
      concepts: Array.isArray(parsed.concepts) ? parsed.concepts : [],
    };
  } catch (err) {
    aiStats.failedCalls++;
    console.error(
      "❌ Gemini API ERROR:",
      err.response?.status,
      err.response?.data || err.message
    );
    return fallbackResponse();
  }
}

module.exports = {
  generateExplanation,
  getAIStats,
  resetCycleStats,
};
