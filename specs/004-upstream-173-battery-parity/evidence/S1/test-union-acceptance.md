# S1 — Test-union acceptance

**Task**: T022 assertion-level acceptance for S1.
**Slice**: S1 — Wire and build registration.
**Date**: 2026-11-26.
**Result**: PASS for the authorized native and Python protocol test union.

Passing test counts alone are not acceptance. Every original native test
function and Python test method is mapped below to its original predicate,
merged contract, preservation/replacement assertion, registration and
execution witness.

## 1. Evidence basis

- Native: 21 functions registered in `main()` and executed by
  `build/engine-tests/protocol dev/tests/engine/protocol_golden.txt`;
  compile exit 0, run exit 0, stdout `native protocol tests passed`, no
  `FAIL` or `UNCAUGHT EXCEPTION` line.
- Python: 37 methods executed by
  `.venv/bin/python -m unittest -v dev.tests.server.test_protocol_python`;
  exit 0, verbose log shows each method `... ok`, `Ran 37 tests ... OK`.
- Logs: `evidence/S1/logs/`.
- Source manifests: `source-manifest-before.txt` and
  `source-manifest-after.txt`, both digest
  `c89cc9680096940a744d6aaa47486c57c9e80631d8814dad7f51ef77b3eeff0f`.
- Registration witness: `evidence/S1/logs/registration-witness.log`.
- Wire witness: `evidence/S1/logs/wire-verification.log`.

## 2. Pre-implementation technical-review corrections recorded

These corrections were incorporated before implementation and strengthen
S1's existing predicates. They do not change the accepted scope, command
matrix, requirement text or task-content identity.

1. **Positive Start boundary coverage**: lane 7, equality of matched and
   capacity, both `prefixTokens` orderings (including discovered prefix above
   capacity), all three `StateSource` values, and both `lostState` boolean
   values, with independent StateSource/lostState domains.
2. **Forced-mask error boundaries**: native malformed forced-count frame
   produces a request-local `InvalidPayloadLength` failure for request 91 and
   the following correct frame still decodes; Python production encoder
   rejects odd forced-token pairing and excessive forced words with
   `REQUEST_ERROR` / `LIMIT_EXCEEDED` and request id 91.
3. **Literal compatibility assertions**: protocol version 17, frame header 16
   and status schema 8 are pinned as literals in both native and Python tests,
   independent of peer constants.

## 3. Native assertion union (21 functions)

Witness for every row: function registered in `main()` (21/21) and the native
binary exited 0 with no failed check. "Body preserved" means the function body
was not edited in S1; source-level reading confirms every listed original
predicate remains.

| # | Test | Original side | Fixture / stimulus | Original predicate | Target contract | Preserved / replacement assertion | Disposition |
|---:|---|---|---|---|---|---|---|
| 1 | `testGoldenVectors` | Upstream + Battery merge | `protocol_golden.txt`; `clientMessages()`; `engineEvents()` | Golden count; Ready length/offsets; Start length `16+20` and fields at 16/20/24/28/32; round trips; every client frame decodes to its message; every event serializes to golden; supervision bytes | FR-E01-01–04, FR-U08-01/02, FR-B21 | All Ready and historical capacity assertions preserved. Start is `16+26`; requestId/lane/matched/capacity/prefix/source/lost asserted at 16/24/28/32/36/40/41. Four-field and seven-field round trips preserved/added. Complete Start peer decode added. Twelve positive boundary cases added (3 sources × 2 booleans × prefixes 4160/9000, lane 7, matched = capacity). Raw peer negatives added at 40/41=255, lane 8, matched 8193, capacity 0, truncation, oversize. Literals 17/16/8 pinned. | changed-contract (authorized layout expansion); all original Ready/capacity/golden predicates preserved |
| 2 | `testRequestRoundTrip` | Upstream | `exampleRequest()`, `exampleImageRequest()`, `exampleProgressRequest()` | Request, image request and progress request round-trip equality | FR-U08-01 | Body preserved verbatim | preserved |
| 3 | `testScoreRequestAndDoneLogits` | Upstream | Score request; Done logits/speculation/bounded cases | Score round trip; too few/many/duplicate score tokens; image/constraint/sampling rejection; seeded score; Done layout and invalid logits/counts/speculation | FR-U08-01 | Body preserved verbatim | preserved |
| 4 | `testClientAndEventStreams` | Upstream | `clientMessages()`; `engineEvents()` | All client frames decode in order; all event bytes decode to the same fixture order | FR-U08-01/02 | Body preserved; Start fixture now seven fields with capacity 8192/prefix 4160/Disk/true | preserved (fixture updated) |
| 5 | `testOneByteIncrementalParsing` | Upstream | One request byte at a time | One consumed byte, one frame, decode equality | FR-U08-01 | Body preserved verbatim | preserved |
| 6 | `testLargeIncrementalFrameHasNoGeometricCapacitySlack` | Upstream | 256 KiB + 7 prompt tokens | Chunked parse; payload capacity equals size; decode equality; next frame parses | FR-U08-01 | Body preserved verbatim | preserved |
| 7 | `testImagePixelsMoveOutOfThePayload` | Upstream | 64×32 image > 1 MiB pixels | Pixels point into the frame buffer; decode equality | FR-U08-01 | Body preserved verbatim | preserved |
| 8 | `testHeaderFailures` | Upstream | Valid request; every engine event frame | Bad magic; v12/v13 unsupported; unknown type; event frames unknown; huge size; short payload; invalid magic; sticky parser | FR-E01-04 | All original predicates preserved; version loop extended to 1, 12, 13, 14, 15, 16 | changed-contract (v1 restored, v14/v15/v16 added) |
| 9 | `testTruncationAtEveryBoundary` | Upstream | Every cut of a request frame | Every non-empty cut is fatal `TruncatedFrame`; empty finish succeeds | FR-E01-04 | Body preserved verbatim | preserved |
| 10 | `testMalformedPayloadClassification` | Upstream | Mutated request bytes | Invalid priority; recoverable stream; huge prompt count; wrong score count; zero deadline; NaN sampling; undefined constraint | FR-E01-04 | Body preserved verbatim | preserved |
| 11 | `testPromptAndImageSpanRejections` | Upstream | Requests and image spans | Empty/over-limit prompt; whole generation/head; grid/patch/content/offset/overlap/pixel rules; Inkling 20-pixel patches | FR-U08-01 | Body preserved verbatim | preserved |
| 12 | `testSamplingBlock` | Upstream | Sampling permutations | Invalid temperature/penalties/min_p; boundary valid values; score defaults | FR-U08-01 | Body preserved verbatim | preserved |
| 13 | `testRequestFlags` | Upstream | Request flags | Progress and ignore-EOS accepted; undefined bits and constrained/score misuse rejected | FR-U08-01 | Body preserved verbatim | preserved |
| 14 | `testThinkingBudget` | Upstream | Thinking-budget wire and invalid endings | Field offsets; absent sentinel; end-token count/order rules; score rejection | FR-U08-01 | Body preserved verbatim | preserved |
| 15 | `testBoundedArbitraryStatusJsonAndFrames` | Upstream | Exact-limit and over-limit status JSON; oversized request | Opaque JSON at limit accepted; over limit rejected; oversized client frame fatal | FR-E01-04 | Body preserved verbatim | preserved |
| 16 | `testDetachedLifecycleStatusRoundTrip` | Battery | Detached lifecycle status JSON | Round-trip equality | FR-U08-01 | Body preserved verbatim | preserved (Battery-only) |
| 17 | `testReadyIsOneStaticGenerationHandshake` | Battery | One Ready plus three lifecycle status JSON events | All events decode in order | FR-U08-01 | Body preserved verbatim | preserved (Battery-only) |
| 18 | `testFailureTaxonomy` | Upstream | Error events; Warming/Ready/Start/Tokens/MaskRequest/Error invalid cases | Failure classes; stream-close predicate; invalid sampling; invalid counts/enums; mask tree; error classification | FR-E01-04, FR-U08-01 | All original predicates preserved; added StartEvent source 255 → EngineUnhealthy `InvalidEnumValue` through production encoder | changed-contract (added invalid state source) |
| 19 | `testUnnamedRequestFailuresAreFatal` | Upstream | Unnamed request/cancel/stop; mask responses; one-token limits | Unnamed failures fatal; mask request id 0; forced-word limit; fitting forced words | FR-E01-04, FR-U08-01 | All original predicates preserved; added empty and non-empty mask round trips; malformed forced count first frame is request-local `InvalidPayloadLength` for 91 while the following correct frame decodes | changed-contract (added native forced-mask boundary) |
| 20 | `testInvalidLimitsAndOuterTruncation` | Upstream | Invalid limits; request and mask-response claimed size + 1 | Invalid limits fatal `LimitExceeded`; outer truncation fatal `TruncatedFrame` | FR-E01-04 | Original request predicates preserved; added the mask-response outer-truncation fatal assertion | changed-contract (added mask-specific outer truncation) |
| 21 | `testFuzzLikeInputsAndMutations` | Upstream | 3000 random byte streams; 2000 mutations | Parser progress/termination invariants; no crash | FR-E01-04 | Body preserved verbatim | preserved |

## 4. Python assertion union (37 methods)

Witness for every row: method appears in the verbose unittest output as
`... ok`; complete suite `Ran 37 tests ... OK`, exit 0. "Body preserved" means
the method body was not edited in S1.

| # | Test | Original side | Fixture / stimulus | Original predicate | Target contract | Preserved / replacement assertion | Disposition |
|---:|---|---|---|---|---|---|---|
| 1 | `test_start_capacity_validation` | Battery | StartEvent(1,0,0,0), (1,0,641,640), (1,0,100,640) | Zero capacity and matched > capacity fatal; valid round trip; capacity below static Ready; truncated fatal; v12/v13 event and client-peer rejection | FR-B03-09, FR-E01-04 | All original predicates preserved; raw bytes 40/41 = 255 fatal `INVALID_ENUM_VALUE` with request id; version loop extended to 1, 12, 13, 14, 15, 16 for event and client peer | changed-contract (raw enum/bool and old versions added) |
| 2 | `test_ready_and_start_wire_offsets` | Battery | `ready` and `start` golden lines | Ready fields; Start length `16+20`; `<QIII` fields (91,2,4096,8192); every cut 16..len-1 fatal; full decode equals fixture | FR-E01-01–04 | Ready predicates preserved. Literals 17/16/8. Start length `16+26`; `<QIIIIBB` = (91,2,4096,8192,4160,DISK,1). Twelve independent positive cases added (literal mutation and `native_peer` serialization). Negatives added: lane 8 `INVALID_COUNT`, request id 0 `INVALID_REQUEST_ID`, capacity 0 `INVALID_COUNT`, matched 8193 `INVALID_COUNT`, payload 25 `INVALID_PAYLOAD_LENGTH`, payload 27 `FRAME_TOO_LARGE`. Truncation loop preserved. | changed-contract (authorized layout expansion); all Ready/truncation predicates preserved |
| 3 | `test_client_frames_match_golden` | Upstream | `client_messages()`; mask response with forced tokens | Every client message serializes to its golden bytes | FR-U08-01/02, FR-E01-04 | Original golden loop preserved. Added full and empty-forced-vector production round trips; odd pair `(1,)` and excessive `(1,2)*(MAX_FORCED_WORDS//2+1)` reject with `REQUEST_ERROR` / `LIMIT_EXCEEDED`, request 91 | changed-contract (added forced-mask production encoder boundaries) |
| 4 | `test_events_decode_from_golden` | Upstream | `engine_events()`; golden | Every event decodes to its fixture | FR-U08-02 | Body preserved; Start fixture now seven fields with capacity 8192 | preserved (fixture updated) |
| 5 | `test_the_server_times_the_engine_by_its_own_budgets` | Upstream | Golden `supervision` line | Six budgets equal `SUPERVISION` | FR-U08-01 | Body preserved verbatim | preserved |
| 6 | `test_ready_and_start_failure_validation` | Upstream | Warming/Ready/StartFailed events | Invalid counts/kinds/bounds; wrong Ready stop count; fatal classification | FR-E01-04 | Body preserved verbatim | preserved |
| 7 | `test_progress_wire_validation` | Upstream | Progress request/event | Flag placement; round trip; invalid counts fatal | FR-U08-01 | Body preserved verbatim | preserved |
| 8 | `test_score_request_wire_layout_and_roundtrip` | Upstream | Score request | Score count and token offsets; round trip | FR-U08-01 | Body preserved verbatim | preserved |
| 9 | `test_maximum_score_domain_roundtrips_without_truncation` | Upstream | Maximum score domain | Exact domain round trip | FR-U08-01 | Body preserved verbatim | preserved |
| 10 | `test_penalty_and_min_p_ranges_are_refused_by_the_encoder` | Upstream | Penalty/min_p permutations | Encoder accepts exact ranges and rejects outside values | FR-U08-01 | Body preserved verbatim | preserved |
| 11 | `test_request_frame_copies_pixels_once` | Upstream | Large image request | Pixel copy count / buffer ownership | FR-U08-01 | Body preserved verbatim | preserved |
| 12 | `test_request_validation_runs_once` | Upstream | Valid request | Validation call count | FR-U08-01 | Body preserved verbatim | preserved |
| 13 | `test_score_request_rejects_generation_combinations` | Upstream | Score/generation combinations | Invalid combinations request-scoped | FR-U08-01 | Body preserved verbatim | preserved |
| 14 | `test_done_option_logits_wire_layout_and_roundtrip` | Upstream | Done with option logits | Offset/count/round trip | FR-U08-01 | Body preserved verbatim | preserved |
| 15 | `test_done_speculative_counts_round_trip_and_reject_inconsistent_totals` | Upstream | Speculative counts | Round trip and inconsistent totals rejected | FR-U08-01 | Body preserved verbatim | preserved |
| 16 | `test_done_option_logits_validation` | Upstream | Invalid logits/counts | Invalid cases fatal/request-scoped as classified | FR-E01-04 | Body preserved verbatim | preserved |
| 17 | `test_an_inkling_image_request_round_trips_with_its_patch_side` | Upstream (target add relative to Battery) | Inkling 20-pixel patch image | Round trip preserves patch side/pixels | FR-U08-01 | Body preserved verbatim | preserved |
| 18 | `test_an_image_s_content_lies_inside_its_grid` | Upstream (target add relative to Battery) | Image content/grid boundaries | Content outside grid rejected; full-grid content accepted | FR-U08-01 | Body preserved verbatim | preserved |
| 19 | `test_request_header_and_binary_prompt` | Upstream | Request header and prompt words | Header offsets, prompt words, flags and counts | FR-U08-01 | Body preserved verbatim | preserved |
| 20 | `test_thinking_budget_follows_the_cache_salt` | Upstream | Thinking-budget wires | Offset, absent sentinel, end rules, errors | FR-U08-01 | Body preserved verbatim | preserved |
| 21 | `test_generation_prompt_must_leave_a_prompt_token` | Upstream | Generation prompt equal to prompt | Rejected request-scoped | FR-U08-01 | Body preserved verbatim | preserved |
| 22 | `test_head_must_leave_a_prompt_token` | Upstream (target add relative to Battery) | Head equal to prompt | Rejected request-scoped | FR-U08-01 | Body preserved verbatim | preserved |
| 23 | `test_request_flags_follow_the_generation_prompt` | Upstream | Flag permutations | Valid flags accepted, invalid bits rejected | FR-U08-01 | Body preserved verbatim | preserved |
| 24 | `test_token_words_must_be_exact_uint32_ints` | Upstream | Token input types | Non-uint32 words rejected | FR-U08-01 | Body preserved verbatim | preserved |
| 25 | `test_refresh_request_deadline_changes_only_the_absolute_deadline` | Upstream | Refreshed request bytes | Only absolute deadline changes | FR-U08-01 | Body preserved verbatim | preserved |
| 26 | `test_refresh_request_deadline_leaves_an_unparsable_frame_alone` | Upstream | Unparsable frame | Unchanged | FR-U08-01 | Body preserved verbatim | preserved |
| 27 | `test_refresh_request_deadline_preserves_invalid_sampling_bits` | Upstream | NaN bit patterns | Sampling bits preserved | FR-U08-01 | Body preserved verbatim | preserved |
| 28 | `test_client_frames_and_events_each_share_one_stream` | Upstream | All client messages; all engine events | Decode order equality | FR-U08-02 | Body preserved; Start fixture updated | preserved (fixture updated) |
| 29 | `test_one_byte_incremental_parser` | Upstream | All engine events | One byte per step; decode order equality | FR-U08-02 | Body preserved; Start fixture updated | preserved (fixture updated) |
| 30 | `test_header_failures_are_protocol_fatal` | Upstream | Valid event; mutated headers | Bad magic, v1 unsupported, unknown type, huge/short payload, invalid magic, sticky parser | FR-E01-04 | Body preserved verbatim; v1 rejection already present | preserved |
| 31 | `test_every_nonempty_truncation_is_fatal` | Upstream | Every cut of an error event | Every non-empty cut fatal `TRUNCATED_FRAME`; empty finish succeeds | FR-E01-04 | Body preserved verbatim | preserved |
| 32 | `test_malformed_payloads_have_strict_classification` | Upstream | Tokens/Error mutants | Count mismatch and error classification failures | FR-E01-04 | Body preserved verbatim | preserved |
| 33 | `test_status_json_is_opaque_length_delimited_and_bounded` | Upstream | Status JSON at/over limit | Opaque content; exact bound accepted; over bound rejected | FR-E01-04 | Body preserved verbatim | preserved |
| 34 | `test_failure_taxonomy` | Upstream | Error events | Failure classes and stream-close predicate | FR-E01-04 | Body preserved verbatim | preserved |
| 35 | `test_unnamed_request_failures_are_fatal` | Upstream | Unnamed requests/masks | Unnamed failures fatal; named failures request-scoped | FR-E01-04 | Body preserved verbatim | preserved |
| 36 | `test_overflow_lengths_fail_before_allocation` | Upstream | Huge declared lengths | Fatal before allocation | FR-E01-04 | Body preserved verbatim | preserved |
| 37 | `test_random_malformed_inputs_and_valid_frame_mutations_do_not_crash` | Upstream | Random bytes/mutations | No crash; parser invariants | FR-E01-04 | Body preserved verbatim | preserved |

## 5. Changed predicate detail (old vs merged)

### 5.1 StartEvent wire layout

| Item | Old upstream | Old Battery | Merged |
|---|---|---|---|
| Payload bytes | 22 | 20 | 26 |
| Native fixed bytes | `kStartFixedBytes = 22` | `20` | `26` |
| Python struct | `"<QIIIBB"` | `"<QIII"` | `"<QIIIIBB"` |
| `requestId` | 16 | 16 | 16 |
| `lane` | 24 | 24 | 24 |
| `matchedPromptTokens` | 28 | 28 | 28 |
| `capacityTokens` | — | 32 | 32 |
| `prefixTokens` | 32 | — | 36 |
| `stateSource` | 36 | — | 40 |
| `lostState` | 37 | — | 41 |

Native `testGoldenVectors` retained the captured assertions
`start.size() == 16 + 20`, `loadU32(start,16) == 91`, `loadU32(start,20) == 0`,
`loadU32(start,24) == 2`, `loadU32(start,28) == 4096`,
`loadU32(start,32) == 8192`; the length is now `16 + 26`, and
`loadU64(start,16) == 91`, `loadU32(start,36) == 4160`, `start[40] == 2`,
`start[41] == 1` were added. The Python test replaced `16 + 20` / `<QIII`
(91,2,4096,8192) with `16 + 26` / `<QIIIIBB`
(91,2,4096,8192,4160,DISK,1) and added the independent positive/negative
matrix above.

### 5.2 Incompatible versions

| Test | Old stimulus | Merged stimulus | Classification |
|---|---|---|---|
| Native `testHeaderFailures` | v12, v13 | v1, v12, v13, v14, v15, v16 | ProtocolFatal `UnsupportedVersion` |
| Python `test_start_capacity_validation` | v12, v13 event + client peer | v1, v12, v13, v14, v15, v16 event + client peer | event ProtocolError; client peer `ValueError` |

The Python `test_header_failures_are_protocol_fatal` v1 rejection remains
independently preserved.

### 5.3 Native state-source / boolean / count boundaries

| Stimulus | Old behavior | Merged behavior |
|---|---|---|
| Production `StartEvent` with state source 255 | Not rejected | EngineUnhealthy `InvalidEnumValue` |
| Peer raw `start[40] = 255` | Upstream peer accepted any source byte | `std::runtime_error("invalid start event")` |
| Peer raw `start[41] = 255` | Upstream peer used `!= 0` | `std::runtime_error("invalid start event")` |
| Peer lane 8 | No merge-time lane check in the peer | `invalid start event` |
| Peer capacity 0 | Accepted by the Battery 4-field peer | `invalid start event` |
| Peer matched 8193 > capacity 8192 | Accepted | `invalid start event` |
| Start truncated / declared 27 bytes | Truncation/trailing checks | `native frame is truncated` / `native event payload has trailing bytes` |

### 5.4 Python state-source / boolean / count boundaries

| Stimulus | Merged classification |
|---|---|
| Lane 8 | ProtocolFatal `INVALID_COUNT` |
| Request id 0 | ProtocolFatal `INVALID_REQUEST_ID` |
| Capacity 0 | ProtocolFatal `INVALID_COUNT` |
| Matched 8193 > capacity 8192 | ProtocolFatal `INVALID_COUNT` |
| State source 255 or lost byte 255 (raw offsets 40/41) | ProtocolFatal `INVALID_ENUM_VALUE`, request id preserved |
| Payload 25 (< 26) | ProtocolFatal `INVALID_PAYLOAD_LENGTH` |
| Payload 27 (> 26) | ProtocolFatal `FRAME_TOO_LARGE` |

### 5.5 Forced-mask boundary

- Native `MaskResponse` remains fixed 24-byte `<QQII>` plus mask words then
  forced tokens. Empty and non-empty round trips are asserted with the
  original request 91 / mask-request 7 / mask words
  `{0xffffffff, 0, 0xa5a5a5a5}`.
- A first frame with intact outer framing and declared forced count 5 while
  carrying 6 words yields RequestError `InvalidPayloadLength` for request 91;
  the following valid empty-forced frame decodes. This is a native framing
  boundary, not Python encoder-side odd-pair validation.
- Python production encoder: `(1,)` odd pairing and
  `(1,2)*(MAX_FORCED_WORDS//2+1)` excessive words both fail with
  `REQUEST_ERROR` / `LIMIT_EXCEEDED`, request id 91.
- The independent Python peer's forced-mask parser was preserved; it is not
  claimed as proof of the native malformed forced-count boundary.
- A mask response whose header declares one byte more than its outer payload
  is asserted as ProtocolFatal `TruncatedFrame`, alongside the preserved
  request outer-truncation assertion.

### 5.6 Golden and fixture transformation

- The upstream side of the single golden conflict was used; all target
  request, vision, head and forced-mask bytes were preserved.
- All 30 frame entries were rewritten from protocol version 16 to 17.
- The Start frame gained capacity 8192 at payload offset 16 (absolute 32) and
  its payload length changed 22 → 26.
- The 31 names (including `supervision`) are unique and unchanged in identity.
- `supervision` remains a non-frame 24-byte entry.
- Opaque status JSON content remains the historical schema-6 text; this is not
  the production status schema constant.
- The golden vectors were not regenerated from the implementation under test.
- Both native and Python Start fixtures are
  `{91, 2, 4096, 8192, 4160, StateSource::Disk / DISK, true}`.

## 6. Registration and execution witness

- Native registration: all 21 original functions appear in `main()`; the
  source-level list is in `logs/registration-witness.log`. Compile and run
  exit codes are 0.
- Python registration: all 37 methods appear in the verbose unittest output,
  each `... ok`; suite result `OK`, exit code 0.
- No test was deleted, renamed, filtered, skipped, or replaced by a count.
- Zero original positive or negative predicates were lost. Changed rows retain
  every original predicate and add the merged/boundary predicate.
- No newly skipped case requires approval; there are none.
- Each row has both a registration witness (named function/method in
  `logs/registration-witness.log`) and an execution witness (the clean native
  run or the named `... ok` line in `logs/python-run.log`).
- `dev/native.mk` source witness: `TEST_DRAFT_VOCABULARY` and all five Battery
  targets remain in the shared build list and common recipe, with CPU/Metal
  execution recipes and dependency rules; the independent protocol target
  remains a three-file closure. See `targeted-execution.md` §6.

## 7. Source locations of the preserved/merged assertion bodies

Final post-edit locations, read directly from the source tree. For unchanged
tests this is the preserved body; for changed tests the same location contains
the preserved body plus the listed additions.

Native `dev/tests/engine/protocol_test.cpp`:

```text
339  testGoldenVectors
460  testRequestRoundTrip
495  testScoreRequestAndDoneLogits
612  testClientAndEventStreams
641  testOneByteIncrementalParsing
684  testLargeIncrementalFrameHasNoGeometricCapacitySlack
721  testImagePixelsMoveOutOfThePayload
743  testHeaderFailures
797  testTruncationAtEveryBoundary
822  testMalformedPayloadClassification
878  testPromptAndImageSpanRejections
974  testSamplingBlock
1054 testRequestFlags
1079 testThinkingBudget
1146 testBoundedArbitraryStatusJsonAndFrames
1179 testDetachedLifecycleStatusRoundTrip
1185 testReadyIsOneStaticGenerationHandshake
1200 testFailureTaxonomy
1270 testUnnamedRequestFailuresAreFatal
1343 testInvalidLimitsAndOuterTruncation
1369 testFuzzLikeInputsAndMutations
```

Python `dev/tests/server/test_protocol_python.py`:

```text
344  test_start_capacity_validation
371  test_ready_and_start_wire_offsets
437  test_client_frames_match_golden
464  test_events_decode_from_golden
470  test_the_server_times_the_engine_by_its_own_budgets
478  test_ready_and_start_failure_validation
516  test_progress_wire_validation
531  test_score_request_wire_layout_and_roundtrip
548  test_maximum_score_domain_roundtrips_without_truncation
563  test_penalty_and_min_p_ranges_are_refused_by_the_encoder
636  test_request_frame_copies_pixels_once
699  test_request_validation_runs_once
711  test_score_request_rejects_generation_combinations
760  test_done_option_logits_wire_layout_and_roundtrip
782  test_done_speculative_counts_round_trip_and_reject_inconsistent_totals
811  test_done_option_logits_validation
870  test_an_inkling_image_request_round_trips_with_its_patch_side
878  test_an_image_s_content_lies_inside_its_grid
895  test_request_header_and_binary_prompt
957  test_thinking_budget_follows_the_cache_salt
1007 test_generation_prompt_must_leave_a_prompt_token
1020 test_head_must_leave_a_prompt_token
1033 test_request_flags_follow_the_generation_prompt
1061 test_token_words_must_be_exact_uint32_ints
1096 test_refresh_request_deadline_changes_only_the_absolute_deadline
1119 test_refresh_request_deadline_leaves_an_unparsable_frame_alone
1135 test_refresh_request_deadline_preserves_invalid_sampling_bits
1156 test_client_frames_and_events_each_share_one_stream
1169 test_one_byte_incremental_parser
1182 test_header_failures_are_protocol_fatal
1221 test_every_nonempty_truncation_is_fatal
1229 test_malformed_payloads_have_strict_classification
1257 test_status_json_is_opaque_length_delimited_and_bounded
1270 test_failure_taxonomy
1327 test_unnamed_request_failures_are_fatal
1379 test_overflow_lengths_fail_before_allocation
1402 test_random_malformed_inputs_and_valid_frame_mutations_do_not_crash
```

## 8. Coverage disposition

| Coverage | Disposition | Basis |
|---|---|---|
| E01-01, E01-02, E01-03, E01-04 codec predicates | CLOSED for S1 codec/peer/fixture | Merged 26-byte Start, seven fields, cross-peer golden agreement, capacity/enum/boolean/version failures |
| U08-01, U08-02 codec/peer/fixture predicates | CLOSED for S1 codec/peer/fixture | Native and Python peers agree on literal golden bytes; forced-mask payload fidelity; neither side validated alone |
| E02-01, E02-02, E02-03 | OPEN | Native admission and Engine delivery belong to S2 T029/T030/T033/T035 and S3 T041/T044/T046 |
| E03-01, E03-02, E03-03 | OPEN | Deferred writer/replay belongs to S2 T029/T030/T033/T035 |
| U08 end-to-end public serving | OPEN | S2/S3/S5 witnesses; T090 reconciles |

No live serving, Battery recovery, full library validation or physical
acceptance is claimed. T023–T026 remain independently reviewer-owned.
