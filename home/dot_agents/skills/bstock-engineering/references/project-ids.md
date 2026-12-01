# B-Stock Stable ID Reference

All IDs in this file are stable cached values. Do not look these up via MCP tools unless verifying a discrepancy.

## Atlassian (Jira is deprecated since 2026-12-01 — kept for reading old tickets and for Confluence, which is still live)

| Key | Value |
|-----|-------|
| Cloud ID | `8fd1c100-2018-43ac-bdc1-ca69369799c3` |
| Instance URL | `https://bstock.atlassian.net` |
| Mike's User ID | `712020:102e13ca-76c4-4a0c-89e1-c9fc45369c5d` |

## GitLab

| Key | Value |
|-----|-------|
| Instance URL | `https://gitlab.bstock.io` |
| Mike's Username | `mike.greiling` |
| Mike's User ID | `421` (B-Stock instance only, not gitlab.com) |

## GitLab Project IDs — Frontend Projects

| Project | ID |
|---------|-----|
| `fe-core` | `506` |
| `fe-scripts` | `544` |
| `accounts-portal` | `400` |
| `cs-portal` | `721` |
| `seller-portal` | `508` |
| `home-portal` | `768` |
| `cops-portal` | `848` |
| `cms-portal` | `891` |
| `crosslister` | `888` |
| `dsk` | `41` |
| `sunrise` | `61` |

## GitLab Project IDs — 3MP Microservices

Most 3MP services live under `b-stock/code/three-mp/svc/` in GitLab. Common libraries live under `b-stock/code/three-mp/common/`.

### svc/

| Service Name | Project ID |
|-------------|-----------|
| `account` | `522` |
| `api-client-generator` | `614` |
| `auction` | `582` |
| `bridge` | `607` |
| `contract` | `759` |
| `crosslisting` | `887` |
| `dead-letter` | `831` |
| `dispute` | `504` |
| `docserv` | `565` |
| `erp` | `605` |
| `ingestion` | `661` |
| `integration` | `770` |
| `listing` | `628` |
| `location` | `546` |
| `notification` | `576` |
| `offering` | `735` |
| `order` | `515` |
| `order-process` | `722` |
| `payments/methods` | `520` |
| `payments/payments-shared` | `563` |
| `payments/transactions` | `519` |
| `pdf-gen` | `626` |
| `review` | `583` |
| `risk` | `802` |
| `saved-search` | `798` |
| `search` | `603` |
| `seller-migration` | `625` |
| `shipment` | `524` |
| `subscription` | `577` |
| `tax` | `923` |
| `tms` | `516` |
| `watchlist` | `561` |
| `3mp-att-aomp-orders` | `892` |

### common/

| Library Name | Project ID |
|-------------|-----------|
| `agent-skills` | `840` |
| `authorization` | `528` |
| `ci` | `685` |
| `ci-libs` | `820` |
| `ci-pipelines` | `819` |
| `ci-tools` | `821` |
| `code-quality` | `525` _(formerly `bstock-eslint-config`; path `b-stock/code/three-mp/common/code-quality`, not `fe/` — verified 2026-11-02)_ |
| `dev-deps` | `569` |
| `i18n-shared` | `838` |
| `logging` | `529` |
| `nestjs-utils` | `532` |
| `qa-assistant` | `897` |
| `skeleton-nestjs` | `514` |

## Jira Project IDs (deprecated — historical; Hopper equivalents are in `hopper-workflow.md`, *Old to new*)

| Project Key | Name | Jira Project ID | Board ID |
|------------|------|----------------|---------|
| `FP` | Foundations Pod (Mike's primary team) | `10200` | `316` |
| `SPR` | Team Sprinters (Mike's former team) | `10059` | `59` |
| `BP` | Buyer Pod | _(look up if needed)_ | — |
| `SP` | Seller Pod | _(look up if needed)_ | — |
| `MULA` | Team MULA | _(look up if needed)_ | — |
| `TBD` | Team TBD | _(look up if needed)_ | — |
| `ZRO` | Team ZERO | _(look up if needed)_ | — |
| `WRH` | Team WRH | _(look up if needed)_ | — |
| `GLOB` | 3MP Global | _(look up if needed)_ | — |
| `BUGS` | Bug Triage | _(look up if needed)_ | — |

## Jira Custom Field IDs (deprecated — historical)

| Field | Custom Field ID |
|-------|----------------|
| Story Points | `customfield_10049` (classic float field; the FP board reads this) |
| Story point estimate | `customfield_10043` (newer jsw field; also present on FP Stories — harmless to set both) |
| Sprint | `customfield_10018` |
| Epic Link | `customfield_10013` |

Jira link type IDs are documented in `jira-workflow.md`
