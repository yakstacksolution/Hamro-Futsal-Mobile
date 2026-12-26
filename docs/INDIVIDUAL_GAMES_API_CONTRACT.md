# Individual games: API contract

A player without a team can join a game alone, and a host can post a game and
let players fill the open places. Everyone in the game shares one group chat.

**Status:** the app screens are ready but run on sample data. None of the
endpoints below exist yet; the paths and names are proposals. Team opponent
matches (`/auth/opponent-requests`) stay exactly as they are.

## What to build

| # | Endpoint | Purpose |
|---|---|---|
| 1 | `GET /auth/individual-games` | Open games, and my games |
| 2 | `GET /auth/individual-games/{id}` | One game with its players |
| 3 | `POST /auth/individual-games` | Host posts a game |
| 4 | `POST /auth/individual-games/{id}/join` | Take a place |
| 5 | `POST /auth/individual-games/{id}/leave` | Give the place back |
| 6 | `POST /auth/individual-games/{id}/cancel` | Host cancels the game |
| 7 | Group chat | Created and kept in step by the server (no new endpoint) |

These already exist and are reused unchanged: `/match-formate`,
`/opponent-levels`, `/positions`, the booking endpoints and `/conversations`.

## Conventions

- All endpoints need the user's bearer token.
- Times are Asia/Kathmandu wall-clock: dates `YYYY-MM-DD`, times `HH:mm`.
- Money is in whole NPR.
- Success: `{ "success": true, "message": "…", "data": … }`.
- Error: `{ "success": false, "message": "…", "code": "…", "errors": { } }`.
  The app shows `message` to the user, so write it as a clear sentence.
  `errors` is only for `422`, keyed by field name.
- Never return another player's phone number or email.

## The game object

Endpoints 2 to 6 return this object as `data`. The list (1) returns the same
object for each item.

```json
{
  "id": 12,
  "status": "open",
  "date": "2026-12-28",
  "start_time": "18:00",
  "end_time": "19:00",
  "match_format": { "id": 1, "name": "5v5", "total_players": 10 },
  "level": { "id": 2, "title": "Intermediate" },
  "venue": {
    "source": "booking",
    "booking_id": 622,
    "venue_id": 34,
    "name": "Green Turf Arena",
    "court_name": "Court A",
    "address": "Baneshwor, Kathmandu"
  },
  "total_players": 10,
  "friends_count": 2,
  "joined_count": 4,
  "spots_left": 6,
  "wanted_positions": [ { "id": 1, "title": "Goalkeeper" } ],
  "cost": {
    "court_fee": 1500,
    "rule": "everyone",
    "price_per_player": 150
  },
  "note": "Bring a dark and a light shirt.",
  "players": [
    { "user_id": 4, "name": "Asha", "is_host": true, "position": null },
    { "user_id": 9, "name": "Bikash", "is_host": false,
      "position": { "id": 4, "title": "Forward" } }
  ],
  "is_host": false,
  "has_joined": true,
  "conversation_id": 881,
  "created_at": "2026-12-24 21:19:20"
}
```

| Field | Meaning |
|---|---|
| `status` | `open`, `full`, `completed` or `cancelled` |
| `total_players` | Everyone on the court, host included. Copied from the match format |
| `friends_count` | Places the host filled with people who are not on the app |
| `joined_count` | Number of `players` (host included) + `friends_count` |
| `spots_left` | `total_players - joined_count`, never below 0 |
| `wanted_positions` | `[]` means any position is welcome |
| `players[].position` | `null` means the player will play anywhere |
| `is_host`, `has_joined` | About the signed-in user. The host counts as joined |
| `conversation_id` | Only for people in the game; `null` for everyone else |

**Price.** With rule `everyone`, `price_per_player` is `court_fee ÷
total_players`, rounded up to a whole rupee. With rule `host` it is `0`.
Payment happens at the venue; nothing is charged in the app.

## 1. List games: `GET /auth/individual-games`

| Query | Values |
|---|---|
| `tab` | `open` (default) or `mine` |
| `position_id` | Optional, for `tab=open`. Games that want this position, **plus** games that accept any position |
| `page`, `per_page` | Default `1` and `15` |

- `open`: status `open`, not started yet, and the user is not in it.
- `mine`: games the user hosts or joined that have not finished. Leave out
  cancelled games.
- Sort both by date and start time, soonest first.

```json
{
  "success": true,
  "data": {
    "items": [ { } ],
    "pagination": {
      "current_page": 1, "last_page": 1, "per_page": 15,
      "total": 0, "has_more_pages": false
    },
    "summary": { "open": 6, "mine": 2 }
  }
}
```

`summary` counts ignore `position_id` and paging.

## 2. Game details: `GET /auth/individual-games/{id}`

Returns the game object. Return `404` when it does not exist. A cancelled game
is still returned, with `status: "cancelled"`, so that an old notification
opens something sensible.

## 3. Post a game: `POST /auth/individual-games`

The app sends everything in one call at the last step. There are no drafts.

Court booked in the app:

```json
{
  "match_format_id": 1,
  "opponent_level_id": 2,
  "open_spots": 7,
  "wanted_position_ids": [1, 2],
  "venue_source": "booking",
  "booking_id": 622,
  "cost_rule": "everyone",
  "note": "Bring a dark and a light shirt."
}
```

Court booked somewhere else (same field names as the opponent-request venue
step). Replace `venue_source` and `booking_id` with:

```json
{
  "venue_source": "external",
  "external_venue_name": "Green Turf",
  "external_address": "Baneshwor",
  "external_date": "2026-12-28",
  "external_start_time": "18:00",
  "external_end_time": "19:00",
  "external_fee_amount": 1500
}
```

| Field | Rule |
|---|---|
| `match_format_id`, `opponent_level_id` | Required, must exist |
| `open_spots` | Required, from 1 to `total_players - 1` |
| `wanted_position_ids` | Optional, may be empty, each must exist |
| `venue_source` | `booking` or `external` |
| `booking_id` | Required for `booking`. Must belong to the user, not be cancelled, rejected or completed, and start in the future |
| `external_*` | Required for `external`. End after start, start in the future, fee above 0 |
| `cost_rule` | `everyone` or `host` |
| `note` | Optional, at most 500 characters |

On success, in one database transaction:

1. Create the game. For a booking, take the date, time, venue and fee from the
   booking and ignore any the client sends.
2. Set `friends_count = total_players - open_spots - 1` (the 1 is the host).
3. Add the host as the first player.
4. Create the group chat with the host in it (section 7).

Return `201` with the game. If the same booking already has an active
individual game or team opponent request, return `409 booking_in_use`.

## 4. Join: `POST /auth/individual-games/{id}/join`

```json
{ "position_id": 1 }
```

`position_id` is optional; `null` means any position. A player may pick a
position that is not in `wanted_positions`: it is a wish, not a limit.

**Two people can tap Join for the last place at the same moment.** Do this in
one transaction:

1. Lock the game row (`SELECT … FOR UPDATE`).
2. Check the status, start time and places left.
3. Add the player, and add them to the group chat.
4. If no place is left, set the status to `full`.

Also put a unique index on `(individual_game_id, user_id)` for players, so
nobody can be in a game twice.

Return `200` with the updated game, including `conversation_id`. The app opens
the chat from that.

## 5. Leave: `POST /auth/individual-games/{id}/leave`

No body. Allowed until the game starts. In one transaction, with the same lock:
remove the player, remove them from the group chat, and set a `full` game back
to `open`. They may join again later.

The host cannot leave; they cancel instead (`403 host_cannot_leave`).

Return `200` with the updated game (`has_joined: false`,
`conversation_id: null`).

## 6. Cancel: `POST /auth/individual-games/{id}/cancel`

No body, host only, allowed until the game starts. Set the status to
`cancelled` and notify every player. **Do not cancel the court booking**: the
app tells the host that it stays.

Return `200` with the game.

## 7. Group chat

The app already has group chat. It opens one with
`GET /conversations/{id}`, using the `conversation_id` from the game.

- Create one conversation per game, with `type: "group"`, when the game is
  posted. Link it with `conversationable_type` and `conversationable_id`.
- Title: format, venue and date, for example `5v5 · Green Turf · Dec 28`.
- Add players as **already accepted** participants. Joining the game is the
  consent, so do not send the group invitation that normal groups use. Return
  `invitation_status: "accepted"` for them.
- Leaving the game removes the player from the chat. They can no longer read
  it or send to it, and lose access to its `private-conversation.{id}` channel.
- Leaving only the chat (`/conversations/{id}/leave`) does not free the place
  in the game.
- After a cancel, keep the chat open so the group can still talk.
- Messages, typing, read receipts and live updates work as they do today.

## 8. Changes the server makes by itself

| When | Do |
|---|---|
| The end time passes | Set the status to `completed` |
| The linked booking is cancelled or rejected | Cancel the game and notify players |
| The linked booking moves to another time | Update the game and notify players |
| The host's account is deleted | Cancel their future games |
| A player's account is deleted | Remove them from future games and free the place |

## 9. Notifications

Push and in-app. Include `type` and `individual_game_id` in the data, both as
strings.

| `type` | Sent to | When |
|---|---|---|
| `individual_game_joined` | Host | A player joins |
| `individual_game_left` | Host | A player leaves |
| `individual_game_full` | Everyone in the game | The last place is taken |
| `individual_game_updated` | Players, not the host | The time or venue changes |
| `individual_game_cancelled` | Players, not the host | The game is cancelled |

## 10. Error codes

| HTTP | `code` | When |
|---|---|---|
| 401 | | Not signed in |
| 403 | `not_host` | Someone else tries to cancel |
| 403 | `host_cannot_leave` | The host tries to leave |
| 404 | `game_not_found` | No such game |
| 409 | `game_full` | No place left |
| 409 | `already_joined` | The user is already in the game |
| 409 | `not_joined` | Leaving a game the user is not in |
| 409 | `game_started` | Join, leave or cancel after the start |
| 409 | `game_cancelled` | Join, leave or cancel after a cancel |
| 409 | `booking_in_use` | The booking already has a game or a team request |
| 422 | `validation_failed` | A field is wrong; see `errors` |
| 429 | | Too many requests; send `data.retry_after` in seconds |

## 11. Suggested tables

**`individual_games`**: `id`, `host_user_id`, `match_format_id`,
`opponent_level_id`, `status`, `venue_source`, `booking_id` (nullable),
`venue_name`, `court_name`, `address`, `date`, `start_time`, `end_time`,
`total_players`, `friends_count`, `court_fee`, `cost_rule`, `note`,
`conversation_id`, timestamps. Index `(status, date, start_time)`.

**`individual_game_players`**: `id`, `individual_game_id`, `user_id`,
`position_id` (nullable), `is_host`, `joined_at`. Unique
`(individual_game_id, user_id)`. Delete the row when a player leaves.

**`individual_game_positions`**: `individual_game_id`, `position_id`. Unique
together.

## 12. Please decide

The contract assumes the first option in each case.

1. **Approval:** does a game go live at once, or wait for an admin as team
   requests can? Assumed: at once. If it waits, add a `pending_approval` status
   and show the game only in the host's `mine` tab until then.
2. **Overlapping games:** may a player join two games at the same time of day?
   Assumed: yes. If not, return `409 time_conflict`.
3. **Removing a player:** may the host remove someone? Assumed: not in this
   version; the app has no button for it.

## 13. Ready when

- [ ] Posting works with a booking and with an outside venue.
- [ ] A 5v5 game with `open_spots: 7` returns `friends_count: 2`,
      `joined_count: 3` and `spots_left: 7`.
- [ ] Two users joining the last place at the same moment: one gets `200`, the
      other `409 game_full`, and the count never passes `total_players`.
- [ ] Joining twice returns `409 already_joined`.
- [ ] A joined player can open the chat and send a message straight away,
      without accepting an invitation.
- [ ] After leaving, the player cannot read or send in the chat, and a full
      game shows as open again.
- [ ] Someone who is not in the game gets `conversation_id: null`.
- [ ] Cancelling notifies the players and leaves the court booking in place.
- [ ] `position_id` also returns the games that accept any position.
- [ ] A court fee of 1505 shared by 10 returns `price_per_player: 151`.
- [ ] No response contains another player's phone number or email.
- [ ] Team opponent requests behave as before.
