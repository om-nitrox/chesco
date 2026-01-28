const axios = require("axios");

/**
 * Normalize a chess.com game
 * (this is VERY IMPORTANT for sync logic)
 */
function normalizeGame(game) {
  return {
    gameId: game.url, // unique & stable
    url: game.url,
    pgn: game.pgn,
    endTime: game.end_time, // unix timestamp
    timeControl: game.time_control,
    rated: game.rated,

    white: {
      username: game.white?.username,
      result: game.white?.result,
    },

    black: {
      username: game.black?.username,
      result: game.black?.result,
    },
  };
}

/**
 * Fetch last N games from chess.com
 * Always returns MOST RECENT games, normalized
 */
async function getLastNGames(username, limit = 10) {
  const archivesRes = await axios.get(
    `https://api.chess.com/pub/player/${username}/games/archives`
  );

  const archives = archivesRes.data.archives;
  if (!archives || archives.length === 0) {
    return [];
  }

  const collectedGames = [];

  // Traverse archives from latest to older
  for (let i = archives.length - 1; i >= 0; i--) {
    if (collectedGames.length >= limit) break;

    const archiveUrl = archives[i];
    const gamesRes = await axios.get(archiveUrl);

    const games = gamesRes.data.games || [];

    // newest first
    for (let j = games.length - 1; j >= 0; j--) {
      collectedGames.push(normalizeGame(games[j]));
      if (collectedGames.length >= limit) break;
    }
  }

  // Final safety sort by endTime (descending)
  collectedGames.sort((a, b) => b.endTime - a.endTime);

  return collectedGames.slice(0, limit);
}

/**
 * Fetch player ratings
 */
async function getPlayerStats(username) {
  const res = await axios.get(
    `https://api.chess.com/pub/player/${username}/stats`
  );

  return {
    blitz: res.data.chess_blitz?.last?.rating ?? null,
    rapid: res.data.chess_rapid?.last?.rating ?? null,
    bullet: res.data.chess_bullet?.last?.rating ?? null,
  };
}

module.exports = {
  getLastNGames,
  getPlayerStats,
};
