# BatScrape Agent Skills

These skills let AI agents collect public web data with
[BatScrape's Apify Actors](https://apify.com/batscrape?fpr=2qb5eg). Sources: Threads, TikTok Shop,
Reddit, Realtor.com listings, TikTok, Douyin and European football. Each skill:

- picks the right input;
- estimates the cost, and asks before a large run;
- caps every run;
- turns the dataset into an answer.

They use the open [Agent Skills](https://agentskills.io) format, so the same folders work in Claude
Code, OpenAI Codex, Gemini CLI, GitHub Copilot, Cursor and any other agent that reads `SKILL.md`.

## Skills

| Skill | What it does | Actor |
|---|---|---|
| [`threads-brand-monitor`](skills/threads-brand-monitor) | Search Threads by keyword, or collect a public account's latest posts. Returns text, authors, engagement, topics, mentions, links and media URLs. | [Threads Scraper](https://apify.com/batscrape/threads-scraper?fpr=2qb5eg) |
| [`tiktok-shop-product-research`](skills/tiktok-shop-product-research) | Collect US TikTok Shop products by keyword or store, plus full product pages and buyer reviews. Returns prices, discounts, ratings, units sold, SKU stock and shipping. | [TikTok Shop Scraper](https://apify.com/batscrape/tiktok-shop-scraper?fpr=2qb5eg) |
| [`reddit-brand-monitor`](skills/reddit-brand-monitor) | Search Reddit posts or comments by keyword across all subreddits. Returns titles, text, subreddits, authors, scores and comment counts. | [Reddit Scraper](https://apify.com/batscrape/reddit-scraper?fpr=2qb5eg) |
| [`real-estate-market-research`](skills/real-estate-market-research) | Collect Realtor.com for-sale, rental and sold listings by city, ZIP code or URL. Returns price, beds, baths, photos, sale and tax history, schools and agents. | [Realtor.com Scraper](https://apify.com/batscrape/realtor-scraper?fpr=2qb5eg) |
| [`tiktok-trend-research`](skills/tiktok-trend-research) | Search TikTok by keyword for unique videos, with sort, date and region filters. Returns creator profiles, engagement, music, hashtags and media URLs. | [TikTok Scraper](https://apify.com/batscrape/tiktok-scraper?fpr=2qb5eg) |
| [`douyin-trend-research`](skills/douyin-trend-research) | Search Douyin (抖音) by keyword for unique posts. Returns creator profiles, engagement, music and media URLs. | [Douyin Scraper](https://apify.com/batscrape/douyin-scraper?fpr=2qb5eg) |
| [`football-scores-and-fixtures`](skills/football-scores-and-fixtures) | Collect live fixtures, results and team profiles for 11 European football competitions and 214 teams. | [FollowScores Scraper](https://apify.com/batscrape/followscores-scraper?fpr=2qb5eg) |

## Install

With the [skills CLI](https://github.com/vercel-labs/skills), for any supported agent:

```bash
npx skills add batscrape/agent-skills
npx skills add batscrape/agent-skills --skill threads-brand-monitor
npx skills add batscrape/agent-skills --skill threads-brand-monitor -a claude-code
```

In Claude Code, each skill is also a plugin. Install one with a single command (Claude Code 2.1.275
or later):

```bash
claude plugin install threads-brand-monitor --marketplace batscrape/agent-skills
```

On older versions, add the marketplace first:

```bash
claude plugin marketplace add batscrape/agent-skills
claude plugin install threads-brand-monitor@batscrape-agent-skills
```

In Gemini CLI, the repo is also an extension that bundles all seven skills:

```bash
gemini extensions install https://github.com/batscrape/agent-skills
```

You can also copy a folder from `skills/` into the folder where your agent looks for skills. Use the
project folder to add a skill to one project, or the personal folder to add it to every project:

| Agent | Project folder | Personal folder |
|---|---|---|
| Claude Code | `.claude/skills/` | `~/.claude/skills/` |
| Codex | `.agents/skills/` | `~/.agents/skills/` |
| Cursor | `.agents/skills/` | `~/.cursor/skills/` |
| Gemini CLI | `.agents/skills/` | `~/.gemini/skills/` |
| GitHub Copilot | `.agents/skills/` | `~/.copilot/skills/` |

## What you need

- An Apify account ([sign up](https://apify.com?fpr=2qb5eg)). The free plan limits some Actors;
  each skill says what its Actor allows.
- Authentication, either:
  - `apify login`, using the [Apify CLI](https://docs.apify.com/cli); or
  - an `APIFY_TOKEN` environment variable.

  The skills never ask you to paste a token into the chat.
- The Apify CLI, or just `curl`.

## Costs

The Actors are pay per event: Apify charges you for each result delivered, plus a small charge for
each run. Every skill:

- states the current prices, checked on 2026-12-10, in `references/gotchas.md`;
- sets a result cap on every run;
- shows a cost estimate;
- asks before a run that would cost over $10.

## Responsible use

The Actors collect public data only. Respect the source platforms' terms and the privacy laws that
apply to you. Don't use the data for spam or unsolicited outreach.

## Disclosure

BatScrape builds the Actors these skills run, and earns from their use on Apify. Apify links in this
repository carry BatScrape's affiliate code. BatScrape is not affiliated with, endorsed by or
sponsored by Meta, Threads, TikTok, ByteDance, Douyin, Reddit, Realtor.com, or the football
competitions and clubs the data covers.

## Development

Validate every skill, then rebuild the Claude Code marketplace file from the skills' frontmatter:

```bash
for d in skills/*/; do ruby scripts/validate-skill.rb "$d" || exit 1; done
ruby scripts/build-marketplace.rb
```

## License

[Apache-2.0](LICENSE). For questions, visit [batscrape.com](https://batscrape.com) or write to
info@batscrape.com.
