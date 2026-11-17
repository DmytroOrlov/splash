# Feature 004 — source inventory working evidence

Target d40c250ff248938edebdb91fb6124514e32daeaa; replay 88ddfcf83b4742f5e5aa5d85058d6df96c618ac8.

Status: **partial G0 evidence only**. No G0 sign-off, Plan acceptance, Tasks acceptance or execution approval.

154 paths; 34 conflict paths; 102 stage identities matched against captured bytes; 410 available tree blob comparisons passed. Counts: {'combined auto-merge': 70, 'conflict': 34, 'Battery exact / upstream unchanged': 44, 'historical evidence omitted': 6}. Missing tree snapshots: [].

Hunk excerpts are mechanical evidence, not a proof of semantic compatibility. Owner groups and specific findings are planning dispositions. S4a/S4b is a candidate split, not an approved executable slice. Do not count generic group dispositions as completed independent semantic review.


## `Makefile` — S1

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `64ea354796515abe64c7d30a5c001f39378b982a` / `b0588d162a63fcee001b59965d2a9621cde8812f` / `0ccfe07447403c7c5ba55f0a9db0185954b46324`.
- Captured worktree blob: `9dac953785aa0adae0445c165d23c9cb517dc18a`.
- Battery delta: L292 runtime/engine/ResourceDomainLease.cpp \; L351 runtime/engine/Bootstrap.mm \.
- Upstream delta: L259 runtime/ops/DenseAttention.cpp \; L266 runtime/ops/InklingVision.cpp \; L274 runtime/ops/ShortConvolution.cpp \; L286 runtime/ops/StateCodec.cpp \; +5 additional hunks.
- Planning disposition: Wire capability union, coordinated codec/golden/registration changes.

## `app/Sources/Splash/Chats.swift` — S5

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `77e4387ac06d86877d0edc35f9eed73274a05883` / `e6fafeab91918465b684d59f41e783cb86a88a22` / `d2bf101a5ce30d6facb533501d9f391d00f08147`.
- Captured worktree blob: `35286c75522a67bb0620988163b9f4ed4ce97443`.
- Battery delta: L692 static func message(of data: Data, for messages: [ChatMessage], server: ChatTarget, locale: Locale = .current) -> String? {; L696 let context = server.context.map { "the model’s \(ContextLength.figure($0, locale: locale))-token context" } ?? "the model’s .
- Upstream delta: L103 removed: /// The conversations, one JSON file each in the app's folder, and the one reply that streams.; L138 private struct Pending {; L132 removed: /// The open conversation; nil is a new one, saved once it has a message.; L154 private var pending: Pending?; +35 additional hunks.
- Planning disposition: Public serving/Swift/CLI union with effective capacity, passive readiness and exact fixture assertions.

## `app/Sources/Splash/MainView.swift` — S5

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `49fdd999a0c37095e9c163ac330d0cd4797647e5` / `b309dc2d5a49cb055a35147428bb6eacb8296a8e` / `f948048f7b69ade0586103b1a9b8dec157bddcd3`.
- Captured worktree blob: `2d1e84274f99aa89fbecd47067f8d576a356341e`.
- Battery delta: L417 static func size(_ bytes: Int64, locale: Locale = .current) -> String {; L419 guard gigabytes >= 1 else { return bytes.formatted(.byteCount(style: .file).locale(locale)) }; L427 static func memory(_ bytes: Int64, locale: Locale = .current) -> String {; L429 guard gigabytes >= 1 else { return bytes.formatted(.byteCount(style: .memory).locale(locale)) }; +6 additional hunks.
- Upstream delta: L319 .truncationMode(.tail).
- Planning disposition: Public serving/Swift/CLI union with effective capacity, passive readiness and exact fixture assertions.

## `app/Sources/Splash/Menus.swift` — S5

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `a3a914e0314003e07f9d69eb3a2e48db2c24fade` / `af3750c0edb428f8859f8cf165a5d14dd6b47efb` / `d082fc8229a4fe42c8054b94d76d7e893daf37ec`.
- Captured worktree blob: `52cd554cd0c657343e1d03069a0287c95f87ab84`.
- Battery delta: L110 Figure(value: activity.generation.map { Format.whole($0) }, unit: "tok/s", caption: "Answering", compact: true).
- Upstream delta: L25 .truncationMode(.tail).
- Planning disposition: Public serving/Swift/CLI union with effective capacity, passive readiness and exact fixture assertions.

## `app/Sources/Splash/Preferences.swift` — S5

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `6501949270e0fe35a1d4c5fd690b521c042ab4ca` / `312422536a69eba5872a2dc53a98539aebed27eb` / `3a0aabbf61d3a0dcaa8b4c1b5550cb9ab2a78f5b`.
- Captured worktree blob: `ecdc7d8717cdba352c3923b04d3573a27d73e143`.
- Battery delta: L335 title: { Int($0).map { ContextLength.title($0) } ?? $0 }))),; L351 LaunchOption(; L560 static func title(_ tokens: Int, locale: Locale = .current) -> String {; L565 static func figure(_ tokens: Int, locale: Locale = .current) -> String {; +4 additional hunks.
- Upstream delta: L161 removed: /// sets itself (`--model`, `--model-dir`, `--offline`) and those of one model rather than every; L346 flag: "--max-concurrent-requests", title: "Concurrency limit",; L370 help: "How a hybrid model such as Qwen3.6 keeps the state of the requests it is running. 16-bit takes half the memory. Cached; L372 LaunchOption(; +4 additional hunks.
- Planning disposition: Public serving/Swift/CLI union with effective capacity, passive readiness and exact fixture assertions.

## `app/Sources/Splash/Server.swift` — S5

- Classification: conflict.
- Tree blob IDs (base / Battery / upstream): `c6caf5924a478c0b5b084172d3b5d31659c787e1` / `087b063e9f016dd7aceb21fe2d588d7fa7832223` / `b8da8163be60487391135514f4bf17fe2b8c668d`.
- Captured worktree blob: `6446863e7b726069a5fa37c27dfc07e2b5caafbd`.
- Battery delta: L335 nonisolated static func exitProblem(record: ServeRecord?, pid: pid_t, port: Int, holder: pid_t?, locale: Locale = .current) -; L337 return problem(failure, port: port, locale: locale); L378 nonisolated static func problem(_ failure: ServeRecord.Failure, port: Int, locale: Locale = .current) -> String {; L381 return "It needs \(Format.memory(failure.required_bytes ?? 0, locale: locale)) of memory but the memory limit is "; +2 additional hunks.
- Upstream delta: L43 removed: /// comes quickly; the first start after an update also prepares the GPU's programs then, which; L53 self == .warming ? "A model's first start after an install or an update prepares the GPU and can take a couple of minutes." :; L62 case .ready, .recovering, .failed, .unknown: return nil; L108 private(set) var cacheOff: String?; +13 additional hunks.
- Planning disposition: Preserve target warming/recovering and error presentation plus explicit locale.
- Conflict stage IDs (1/2/3): `c6caf5924a478c0b5b084172d3b5d31659c787e1`, `b8da8163be60487391135514f4bf17fe2b8c668d`, `087b063e9f016dd7aceb21fe2d588d7fa7832223`.

## `app/Sources/Splash/ServerView.swift` — S5

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `57a9d7d291be304ff1991324b3201315d54534ef` / `81c9581e071dd330d6181bbd93365309647364a7` / `eb6ec8aab1e54aadc97855189537a03bf3cba26f`.
- Captured worktree blob: `85b543465f1a87dd820f5e03e4d0519287cb9680`.
- Battery delta: L349 let latency = activity.firstToken.map { Format.latency($0) }; L352 Figure(value: activity.generation.map { Format.whole($0) }, unit: "tok/s", caption: "Answering",; L354 Figure(value: activity.reading.map { Format.whole($0) }, unit: "tok/s", caption: "Reading prompts",; L357 Figure(value: context.map { ContextLength.figure($0) }, caption: "Context limit", help: "The tokens a conversation can hold"); +1 additional hunks.
- Upstream delta: L60 let awaitingVision = state.awaitingVision.filter { $0.id != state.installer.model }; L62 || state.installer.running || state.keyProblem != nil || !awaitingVision.isEmpty {; L97 ForEach(awaitingVision) { model in; L225 .truncationMode(.tail).
- Planning disposition: Public serving/Swift/CLI union with effective capacity, passive readiness and exact fixture assertions.

## `app/Sources/Splash/Transcript.swift` — S5

- Classification: Battery exact / upstream unchanged.
- Tree blob IDs (base / Battery / upstream): `bd0c5aa5b51618cf9b47aa455fbd8553830d8f8f` / `ae5372738110a65c31f4491e47d3627318f03c7e` / `bd0c5aa5b51618cf9b47aa455fbd8553830d8f8f`.
- Captured worktree blob: `ae5372738110a65c31f4491e47d3627318f03c7e`.
- Battery delta: L104 self.init(conversation, askAgain: askAgain, locale: .current, name: name); L109 messages = conversation.messages.map { TranscriptMessage($0, live: nil, asleep: false, locale: locale, name: name) }; L146 init(_ message: ChatMessage, live: ChatStore.Live?, asleep: Bool, locale: Locale = .current, name: (String) -> String) {; L154 line = message.role == .assistant ? ReplyLine(message, live: live, asleep: asleep, locale: locale) : nil; +3 additional hunks.
- Upstream delta: unchanged.
- Planning disposition: Public serving/Swift/CLI union with effective capacity, passive readiness and exact fixture assertions.

## `app/Tests/SplashTests/DrawerTests.swift` — S5

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `c08d9012f5516f32b9b20612ee4678898438e71c` / `21ae372247aa98e368b1bbf4073f005d1bbe0388` / `69942c1ad867e3987283b63c9e6a7a99612e9aa0`.
- Captured worktree blob: `a85bc5de2c4ea9b812d879d2f637fb9d2ca6c234`.
- Battery delta: L794 window.setContentSize(CGSize(width: 480, height: 600)).
- Upstream delta: L216 @Test func theProgramsKeepTheirDataInTheAppsHome() {.
- Planning disposition: Public serving/Swift/CLI union with effective capacity, passive readiness and exact fixture assertions.

## `app/Tests/SplashTests/SplashTests.swift` — S5

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `de5c171d29e466cf98dbcceb07da2ad804643487` / `22d238f478ad9df96183756e0a1304bb5b03704a` / `1ea96ef3f87e4ffc39b0c9940437afa9cbfebfe8`.
- Captured worktree blob: `8bb5bd8a0cecdcef9cabb0e9e197dfc794000e7b`.
- Battery delta: L230 #expect(ContextLength.localizedMessage(Self.moe, locale: Locale(identifier: "en_US")).contains("at most 1,010,000. Past the m; L253 #expect(ContextLength.title(100_000, locale: Locale(identifier: "en_US")) == "100,000 tokens"); L269 func problem(_ failure: ServeRecord.Failure) -> String { Server.problem(failure, port: 8000, locale: Locale(identifier: "en_U; L280 #expect(Server.problem(failure("context_budget", "disk", plan: 73721), port: 8000, locale: Locale(identifier: "de_DE")); +6 additional hunks.
- Upstream delta: L79 "--language-only": "true", "--kv-format": "bf16", "--cached-states": "exact", "--max-cache-disk": "16G",; L87 "--cached-states", "exact", "--max-cache-disk", "16G", "--persistent-cache", "--host", "0.0.0.0",; L146 var ane = ServeSettings(values: ["--recalibrate-ane": "true"]); L154 let off = ServeSettings(values: ["--max-cache-disk": "0", "--language-only": "true", "--disable-ane": "true"]); +38 additional hunks.
- Planning disposition: Public serving/Swift/CLI union with effective capacity, passive readiness and exact fixture assertions.

## `app/Tests/SplashTests/TranscriptTests.swift` — S5

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `4d91ba11cf8e737a73b4b66a736a3ab1bdaec9d5` / `8fa779cc2f8fc85533a151ba4b775faa35b2af71` / `d914c30fc1075266d64680d622646ad74710b7d4`.
- Captured worktree blob: `a289f85478dfd93b407d578ba20bb4863230c587`.
- Battery delta: L26 let page = TranscriptPage(conversation, askAgain: .init(enabled: false, help: "Ask Big Again"), locale: Locale(identifier: "e; L886 let streaming = TranscriptMessage(reply, live: live(), asleep: asleep, locale: Locale(identifier: "en_US"), name: { _ in "Big.
- Upstream delta: L772 func shownPage() async throws -> (Transcript, WKWebView, NSWindow) {.
- Planning disposition: Public serving/Swift/CLI union with effective capacity, passive readiness and exact fixture assertions.

## `dev/Makefile` — S6

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `b41621a2ba21ca04b2e6c4c9e183d5846334f968` / `da790f47f1d32782223700220009ed7e84f0ed51` / `0a0db155c9c78203a82afbd3b4300d2325652ead`.
- Captured worktree blob: `51772e1dc27d9e7d4283ad5c24951b83e52ea04e`.
- Battery delta: L116 # Both suites submit GPU work. Running the sanitizer and validation workloads; L268 # Explicitly opt-in executable: production main.o is never compiled with this seam..
- Upstream delta: L63 # The app's own tests, one at a time; the Python ones cover what packages it.; L69 swift test --package-path app --no-parallel; L177 # The model whose release-check also runs the persistent cache's smoke with; L266 $(if $(filter $(EXACT_STATES_MODEL),$(MODEL)),$(MAKE) --no-print-directory test-http-real \.
- Planning disposition: Historical evidence, integration, architecture and full gates; no prior result counts as current execution.

## `dev/benchmarks/backend_benchmark.mm` — S4b

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `b56e7692bc8b86987a631a7326fdf7b64c3ab386` / `3812cab5ce61c3e9c6debcc33e0bb4d75d56b389` / `0ec77b9bcd1b8941b7a1a103f047e2a5531e8fd0`.
- Captured worktree blob: `cb7d6c8fee708004a348e49a5f83be84e7c07f2c`.
- Battery delta: L1085 engine::Engine engine(engineConfig, resources->cache(), resources->writeBehind(),.
- Upstream delta: L59 SpeculativeCounts speculation;; L82 void started(uint64_t requestId, const engine::StartFound &found,; L84 const uint32_t matchedTokens = found.matchedPromptTokens;; L98 void maskRequested(const ModelMaskRequest &) override {; +35 additional hunks.
- Planning disposition: Retained/disposable residency, target options and compatibility, private recovery/adoption.

## `dev/native.mk` — S1

- Classification: conflict.
- Tree blob IDs (base / Battery / upstream): `8aeb80bc5f66216a99dc77f1f5c98c605e3addaa` / `543eb05bd7fce089684d9878743a3cec5f3fc7cf` / `a762bdd8748f079dcd4bcf5c96ef82d382a7c589`.
- Captured worktree blob: `a67cd84e8323c0f690f3df97fedffd519bd45b49`.
- Battery delta: L26 # builds cannot use the unsanitized engine library. The FD tests link the; L33 runtime/engine/WriteBehind.cpp \; L95 TEST_MEMORY_GOVERNOR_ASAN := $(ENGINE_SANITIZER_BUILD)/memory-governor-asan-ubsan; L144 TEST_NATIVE_LIFECYCLE := $(ENGINE_TEST_BUILD)/native-lifecycle-focused; +25 additional hunks.
- Upstream delta: L14 # Test kernels build with METAL and METALLIB, and four with PROD_METALFLAGS; L79 TEST_ANE_FFN_BREAKER_ASAN := $(ENGINE_SANITIZER_BUILD)/ane-ffn-breaker-asan-ubsan; L106 TEST_ANE_FFN_BREAKER := $(ENGINE_TEST_BUILD)/ane-ffn-breaker; L114 TEST_GGUF_MOE_BIASED := $(ENGINE_TEST_BUILD)/gguf-moe-biased; +68 additional hunks.
- Planning disposition: Union upstream draft-vocabulary and Battery writer/domain/snapshot registrations.
- Conflict stage IDs (1/2/3): `8aeb80bc5f66216a99dc77f1f5c98c605e3addaa`, `a762bdd8748f079dcd4bcf5c96ef82d382a7c589`, `543eb05bd7fce089684d9878743a3cec5f3fc7cf`.

## `dev/tests/engine/EngineHarness.hpp` — S2

- Classification: Battery exact / upstream unchanged.
- Tree blob IDs (base / Battery / upstream): `3aa6d7f1d56ce4cb2894c79ba53ac9471913a3b4` / `d6196292698d6ef6cdf6887fbb50db65ed85a502` / `3aa6d7f1d56ce4cb2894c79ba53ac9471913a3b4`.
- Captured worktree blob: `d6196292698d6ef6cdf6887fbb50db65ed85a502`.
- Battery delta: L68 engine((options_.shape ? options_.shape(model) : void(), config(options_, governor)), cache, persistence, model, events) {; L182 RetainedPersistence persistence{cache};; L271 governor->publishSnapshot();.
- Upstream delta: unchanged.
- Planning disposition: Host ownership, retained cache and page-form/state policy union; preserve caller and fixture predicates.

## `dev/tests/engine/EngineTestSupport.hpp` — S2

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `9d6f079992d5ebc709ff3d3ee1ffd7a95dae8bc8` / `17741838f2e04dd32935ff6a9aa10181f2f71c3b` / `171a9e80f8da00d3f7ef30787e7c62d0a9d0ded3`.
- Captured worktree blob: `5cb0df583c1348b9389d6ad2252830507a0b754a`.
- Battery delta: L223 cache, persistence, model, events) {; L317 RetainedPersistence persistence{cache};.
- Upstream delta: L38 void started(uint64_t requestId, const engine::StartFound &found, uint32_t) override {; L40 starts.push_back(found.matchedPromptTokens);; L54 void maskRequested(const ModelMaskRequest &request) override {; L88 std::vector<engine::StartFound> startsFound;.
- Planning disposition: Host ownership, retained cache and page-form/state policy union; preserve caller and fixture predicates.

## `dev/tests/engine/GovernedHost.hpp` — S2

- Classification: Battery exact / upstream unchanged.
- Tree blob IDs (base / Battery / upstream): `c914103e9fe5c9f63ff6fdaa34fa0eeda6bf5204` / `16349ca50e21b280c6b60d383d1d22eee78ea32f` / `c914103e9fe5c9f63ff6fdaa34fa0eeda6bf5204`.
- Captured worktree blob: `16349ca50e21b280c6b60d383d1d22eee78ea32f`.
- Battery delta: L86 memory.hold("limit", governor.publishSnapshot().headroomBytes - *bytes);.
- Upstream delta: unchanged.
- Planning disposition: Host ownership, retained cache and page-form/state policy union; preserve caller and fixture predicates.

## `dev/tests/engine/LoopFixture.hpp` — S3

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `f7991984643738cc79accb161031f9f6874ec818` / `babcf1f1669de053513ad750caec3d837df368d8` / `ab03625c8e04ae3c516d899497c794edcde82320`.
- Captured worktree blob: `a664d4a2d0bf0ce2e61ef4e38a3facd5231366fc`.
- Battery delta: L102 bool useConfigClocks = false;; L128 clocked(std::move(config), idleReleaseSeconds), idleReleaseSeconds, cache, persistence, executor,; L134 [this] { return status(); }, limits) {; L178 if (options && options->useConfigClocks); +2 additional hunks.
- Upstream delta: L121 budget(tier ? std::make_shared<model::DiskBudget>(.
- Planning disposition: Nullable Engine/control generation, status/admission/FD and independent drain union.

## `dev/tests/engine/ProtocolPeer.cpp` — S1

- Classification: conflict.
- Tree blob IDs (base / Battery / upstream): `bb0cfff16b749b120cae37e8d7daa4c9d482deb2` / `1c760f8e3a1365bef6b0efeb976d4f9e44fcaa34` / `193220fd54e72d2cf4f3e0c5cf8f0e832ea58b5a`.
- Captured worktree blob: `a9834f01f20cf5130d18d47cf54cbc2f43fd64b6`.
- Battery delta: L182 const auto requestId = in.u64();.
- Upstream delta: L109 out.u32(request.headTokens);; L116 out.u32(span.contentHeight);; L136 out.u32(static_cast<uint32_t>(response.forcedTokens.size()));; L138 out.words(response.forcedTokens);; +2 additional hunks.
- Planning disposition: Wire capability union, coordinated codec/golden/registration changes.
- Conflict stage IDs (1/2/3): `bb0cfff16b749b120cae37e8d7daa4c9d482deb2`, `193220fd54e72d2cf4f3e0c5cf8f0e832ea58b5a`, `1c760f8e3a1365bef6b0efeb976d4f9e44fcaa34`.

## `dev/tests/engine/TestEngine.hpp` — S2

- Classification: Battery exact / upstream unchanged.
- Tree blob IDs (base / Battery / upstream): `edef06b31b4e06ebd2323001fe81f2062fdcd7f9` / `5292c3408862e28e085a77d875a74492b5b07395` / `edef06b31b4e06ebd2323001fe81f2062fdcd7f9`.
- Captured worktree blob: `5292c3408862e28e085a77d875a74492b5b07395`.
- Battery delta: L16 #include <vector>; L43 using RetainedPersistence = engine::WriteBehind;; L90 void completionRecipients(std::vector<model::WeightMemory *> &out) override { out.push_back(this); }.
- Upstream delta: unchanged.
- Planning disposition: Host ownership, retained cache and page-form/state policy union; preserve caller and fixture predicates.

## `dev/tests/engine/TestExecutor.hpp` — S2

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `de931c34c0ae2c10b5092f067a8f9ff64d5ba951` / `e5f3bd5e3d28e7399f005de5b5912324bce51d2e` / `a033a7d60aa1f8b7b9c1bb75f90149424bf372c1`.
- Captured worktree blob: `cbc939c1da8a401c9c9cb95dc23546744a4edcfe`.
- Battery delta: L74 bool success = true;; L83 bool finish() override { return control_->success; }; L125 explicit KeptState(std::shared_ptr<OffloadControl> control,; L130 bool canOffload(bool inUse) const noexcept override { return !budget_ || budget_->admits(inUse); }; +4 additional hunks.
- Upstream delta: L187 return {{state_->requestId, {10, 11, 12, 13, 14, 15, 16, 17}, {kNoMaskParent, 0, 1, 2, 3, 4, 5, 6}}};; L220 uint32_t maximumLanes = model::ExecutionLimits::defaultLanes); L415 removed: // The production runtime stores eight verify rows from the lane's; L448 const uint64_t stored = item.logicalPosition + tokens.size() - decodeTokensWithoutKv;; +8 additional hunks.
- Planning disposition: Host ownership, retained cache and page-form/state policy union; preserve caller and fixture predicates.

## `dev/tests/engine/TestKvTier.hpp` — S2

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `5935dea883a73c3b4a83cc485f61ffb4bb89d96f` / `b096e7ffa42dd8ba95434552e40eff357bff0a7b` / `a4e2bdba53183632570b088f0234d16b581fc015`.
- Captured worktree blob: `705b6d59910fa67cfbc080c9e2f4a332476e78f7`.
- Battery delta: L132 [[nodiscard]] engine::KvTier::TierIo retainedIo() const noexcept override {.
- Upstream delta: L17 #include <stdexcept>; L65 removed: // A KV disk tier without a disk: slots count against a quota (or a DiskBudget), transfers finish; L87 uint64_t slotBytes(kv::PageForm form) const override { return form == kv::PageForm::Slim ? 30 : 100; }; L98 std::shared_ptr<engine::KvDiskSlot> acquireSlot(kv::PageForm form, model::DiskBudget::Draw draw) override {; +8 additional hunks.
- Planning disposition: Host ownership, retained cache and page-form/state policy union; preserve caller and fixture predicates.

## `dev/tests/engine/TestWriterPort.hpp` — S2

- Classification: Battery exact / upstream unchanged.
- Tree blob IDs (base / Battery / upstream): `-` / `53c0ff0e4a56d974965135b56001041f98cb1db7` / `-`.
- Captured worktree blob: `53c0ff0e4a56d974965135b56001041f98cb1db7`.
- Battery delta: new file.
- Upstream delta: no captured bytes.
- Planning disposition: Host ownership, retained cache and page-form/state policy union; preserve caller and fixture predicates.

## `dev/tests/engine/ane_ffn_test.mm` — S4a

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `dd492424b358df8d59ca83ee52e3bea34d27915d` / `3086b7d028dee1b3ad55a74f8c8755663d2abf90` / `99a22bceab18cc646221508a8d3627cc4d524e9e`.
- Captured worktree blob: `1ecde49c89be09ffcc026e73de5b6243948bdcaf`.
- Battery delta: L66 #include <thread>; L1052 if (ane::serviceQueueWork() == 0); L1065 const auto deadline = AwakeClock::now() + std::chrono::seconds(60);.
- Upstream delta: L12 removed: //   fp16 barely holds, and rows of a hidden channel of about 1e5; verify() passes every function of either model an; L19 removed: //   command or throwing, and the GPU alone then computes what it computes on its own; so does a Neural Engine slowe; L215 constexpr uint32_t kWeightRows = 1536, kWeightInputs = 2048;; L225 constexpr uint32_t kZeroWeightRow = 700;; +53 additional hunks.
- Planning disposition: Target execution/serialization formats and Battery ownership, integrity and retirement.

## `dev/tests/engine/engine_cache_test.cpp` — S2

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `067db9559e57c9a1c06ee902561e458194c7838c` / `6cf26f8d7e1bb7b8a9d7740234ab16589ad7b293` / `925efb02c819aa49cca797bf52513841ffd168ce`.
- Captured worktree blob: `1331f24f3690f8201108a9a776e1d619b31c735c`.
- Battery delta: L632 auto beforeEdge = fixture.lookup(31);; L634 auto afterEdge = fixture.lookup(33);; L1092 const auto owed = fixture.lookup(129);; L1103 if (!fail) {; +14 additional hunks.
- Upstream delta: L1125 auto budget = std::make_shared<model::DiskBudget>(2 * tier.slotBytes(kv::PageForm::Full));; L1145 require(budget->usedBytes() + tier.slotBytes(kv::PageForm::Full) > budget->limitBytes() && diskBlocks == 2 &&; L1226 auto budget = std::make_shared<model::DiskBudget>(16 * tier.slotBytes(kv::PageForm::Full));; L1270 removed: // Certain reuse per claim class: Start and Optional take the resume point but never a; +14 additional hunks.
- Planning disposition: Host ownership, retained cache and page-form/state policy union; preserve caller and fixture predicates.

## `dev/tests/engine/engine_checkpoints_test.cpp` — S2

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `04e4cc6d3e21f3359112fc5f6a770744d8588202` / `2ea4d50eabf41c28f4c6bbd48ae87b93e9bba14b` / `549bed7ba6e2d1dd53023509fdf957a1097c8f74`.
- Captured worktree blob: `daa9874cafdeabc2f199a074bca0f5432fb501bc`.
- Battery delta: L1194 void testRetainedCheckpointSurvivesEngineReplacement() {; L1385 {"testRetainedCheckpointSurvivesEngineReplacement", testRetainedCheckpointSurvivesEngineReplacement},.
- Upstream delta: L178 executor.decodeStateCaptures = false;; L968 executor.decodeStateCaptures = false;.
- Planning disposition: Host ownership, retained cache and page-form/state policy union; preserve caller and fixture predicates.

## `dev/tests/engine/engine_commands_test.cpp` — S2

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `9a6d1cbd5c0a95119a6483f60d82a0e1ef47a33f` / `858e5540863271b51fe517c19011ec8f7e21596a` / `010195309bcf42ac06d4eff6ddd18b760dd881b5`.
- Captured worktree blob: `e8f2029cf8250b2089745e9db9a5b23cd90d65cf`.
- Battery delta: L27 using splash::test::constrainedRequest;; L131 test::RetainedPersistence persistence_cache{cache};; L136 engine::Engine engine(test::engineConfig(), cache, persistence_cache, model, events);; L159 test::RetainedPersistence persistence_cache{cache};; +25 additional hunks.
- Upstream delta: L140 value.imagePixels.assign(value.images.front().pixelBytes(splash::ops::kImagePatchPixels), 1);; L408 removed: // A lane suspended between its command's passes abandons the command: the other; L441 removed: // The lanes that run again, and those once the suspended one resumes.; L445 const auto rerun = std::find_if(prefills.begin() + 1, prefills.end(),; +9 additional hunks.
- Planning disposition: Host ownership, retained cache and page-form/state policy union; preserve caller and fixture predicates.

## `dev/tests/engine/engine_disk_test.cpp` — S2

- Classification: conflict.
- Tree blob IDs (base / Battery / upstream): `e86ef34a078995f1f36dc18125d7f92278829bb8` / `c8d76c33809d5860028e823ca2e780e812661871` / `22a46f1cf816d07583cc1feaf7f8220ef25e60e2`.
- Captured worktree blob: `437cffafe78bb1e8b9b26142f2b277353de50af6`.
- Battery delta: L16 #include <future>; L53 test::RetainedPersistence persistence_cache{cache};; L59 engine::Engine engine(test::engineConfig(), cache, persistence_cache, executor, events);; L125 test::RetainedPersistence persistence_cache{cache};; +84 additional hunks.
- Upstream delta: L14 #include <ranges>; L697 void testReplyStateLeavesTheReplayPointWrittenBehind() {; L1416 removed: // it fills first.; L1457 engine.submit(prompt(2, std::vector<uint32_t>(42, 2)));; +4 additional hunks.
- Planning disposition: Host ownership, retained cache and page-form/state policy union; preserve caller and fixture predicates.
- Conflict stage IDs (1/2/3): `e86ef34a078995f1f36dc18125d7f92278829bb8`, `22a46f1cf816d07583cc1feaf7f8220ef25e60e2`, `c8d76c33809d5860028e823ca2e780e812661871`.

## `dev/tests/engine/engine_memory_rules_test.cpp` — S2

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `a6092752947766487b8f4cf9b3ace8a43dd3c32b` / `86afb5dbdecf834ecff23462f4cbeab695d3c052` / `0ae358253b3758051ec89f073dea9d49036367d5`.
- Captured worktree blob: `9fc3d1a3e420206f58839210d0c9d9a24ce92d5a`.
- Battery delta: L190 test::RetainedPersistence persistence_cache{cache};; L194 engine::Engine engine{host.connect({}), cache, persistence_cache, model, events};; L517 test::RetainedPersistence persistence_cache{cache};; L521 engine::Engine engine{config, cache, persistence_cache, model, events};; +5 additional hunks.
- Upstream delta: L78 engine.provideMask(id, mask, {});; L323 passes.engine.provideMask(3, mask, {});; L441 void testAStartTakesAQueuedChainItsRequestRestoresLater() {; L1230 harness.model.maximumLanes = model::ExecutionLimits::defaultLanes;; +1 additional hunks.
- Planning disposition: Host ownership, retained cache and page-form/state policy union; preserve caller and fixture predicates.

## `dev/tests/engine/engine_memory_test.cpp` — S2

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `11476dfaa669e2b1b6eb1d7b7679371b5dc430e6` / `2edfdcae382130bf2d89897dd8d2d42cfa79a9eb` / `46b7a2c1b21846e736a263a31d7a117eedcddb76`.
- Captured worktree blob: `b45eafd39f4ad78f30d66b978efdc85bce3589b8`.
- Battery delta: L57 void reachTheLimit(GovernedHost &host) { host.memory.hold("weights", host.governor.publishSnapshot().headroomBytes); }; L73 test::RetainedPersistence persistence_resources{resources};; L77 engine::Engine engine(test::engineConfig(), resources, persistence_resources, executor, events);; L96 test::RetainedPersistence persistence_resources{resources};; +258 additional hunks.
- Upstream delta: L806 void testTheMostLanesAdmitAsMany() {; L1348 executor.decodeStateCaptures = false;; L1416 const uint64_t occupants = lanesFull ? model::ExecutionLimits::defaultLanes : 0;; L1701 for (uint32_t promptTokens : {1U, KvCache::pageTokens - model::ExecutionLimits::targetVerifyRows}) {; +24 additional hunks.
- Planning disposition: Host ownership, retained cache and page-form/state policy union; preserve caller and fixture predicates.

## `dev/tests/engine/engine_release_property_test.cpp` — S2

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `1d46db46cc8f4347ff588d39ee107eda2f3fc409` / `e1d0f1b15f32d2fa5f755731bd6a5571b4a9df48` / `bea0d4c2607addb93ea8307f5146d3d72923af5f`.
- Captured worktree blob: `ad06fded1cece2e7d2b952f75cfc4c00be1b70f0`.
- Battery delta: L92 [[nodiscard]] uint64_t kept(uint64_t owed, std::optional<uint64_t> allocated = std::nullopt) {; L94 const uint64_t room = spill.host.governor.publishSnapshot().headroomBytes + allocated.value_or(0);; L352 const MemoryLedger::CountChecks before = spill.host.governor.publishSnapshot().countChecks;; L360 const MemoryLedger::CountChecks after = spill.host.governor.publishSnapshot().countChecks;; +4 additional hunks.
- Upstream delta: L42 removed: // of `extentPages` pages, its 390 MiB hot block floor scaled to them, with `pageIds` page ids: with ids for every.
- Planning disposition: Host ownership, retained cache and page-form/state policy union; preserve caller and fixture predicates.

## `dev/tests/engine/engine_requests_test.cpp` — S2

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `58dbcacca08a034342e6148544a4e330bb1ff30b` / `6a000d3cd5c5e4c42cb772995328baef029558c5` / `9c4afdfbe5cf1ce620241b69cf9fe56aa3e57370`.
- Captured worktree blob: `2b2d4cfdc14b9f15422041fdcb6aad22aac28491`.
- Battery delta: L1832 test::RetainedPersistence persistence_resources{resources};; L1838 rejects([&] { engine::Engine(config, resources, persistence_resources, executor, events); }, error,.
- Upstream delta: L3 #include "TestCache.hpp"; L28 using splash::test::OffloadControl;; L336 value.imagePixels.assign(value.images.front().pixelBytes(splash::ops::kImagePatchPixels), 1);; L751 EngineRequest conversationTurn(uint64_t id, const std::vector<uint32_t> &prompt, uint32_t output) {; +16 additional hunks.
- Planning disposition: Host ownership, retained cache and page-form/state policy union; preserve caller and fixture predicates.

## `dev/tests/engine/engine_spill_test.cpp` — S2

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `909c91295d526af687c0eb42a5e7ac975b7db61e` / `9c6eb3622f49629a0819155cd898a9c1fc3f0a90` / `66fea29fd719d3d40e1e30bc3daf3ce9df2b0aff`.
- Captured worktree blob: `e8cd564249f4e5523bd2f6f51abce6db6a793db8`.
- Battery delta: L51 test::RetainedPersistence persistence_cache{cache};; L65 engine::Engine engine(config, cache, persistence_cache, model, events);; L3153 const uint64_t idle = spill.host.governor.publishSnapshot().headroomBytes;; L3167 const uint64_t wall = spill.host.governor.publishSnapshot().headroomBytes;; +1 additional hunks.
- Upstream delta: L201 void testAConversionWithCopiesRunsInTheCommandItConvertsFor() {; L284 removed: // block floor, and a dense history and tail window of a page each. Its page ids hold every extent the; L693 removed: // output project, and so 56 tokens of output with the 7 rows past them its last decode step verifies.; L841 spill.model.outputLimits.at(1) == 48 && spill.events.usage.at(1).second == 48 &&; +12 additional hunks.
- Planning disposition: Host ownership, retained cache and page-form/state policy union; preserve caller and fixture predicates.

## `dev/tests/engine/engine_writer_test.cpp` — S2

- Classification: Battery exact / upstream unchanged.
- Tree blob IDs (base / Battery / upstream): `-` / `bcf4993aeef327a32b1bde3fef1487aff9cf2a92` / `-`.
- Captured worktree blob: `bcf4993aeef327a32b1bde3fef1487aff9cf2a92`.
- Battery delta: new file.
- Upstream delta: no captured bytes.
- Planning disposition: Host ownership, retained cache and page-form/state policy union; preserve caller and fixture predicates.

## `dev/tests/engine/fake_memory_test.cpp` — S3

- Classification: Battery exact / upstream unchanged.
- Tree blob IDs (base / Battery / upstream): `cf51871490313139a99daacca08632750c6ee0f6` / `95adee697b14937425be957edf4b0822e6fe2f59` / `cf51871490313139a99daacca08632750c6ee0f6`.
- Captured worktree blob: `95adee697b14937425be957edf4b0822e6fe2f59`.
- Battery delta: L123 require(governor->publishSnapshot().headroomBytes == 1 * kGiB, "a refused allocation left a reservation behind");.
- Upstream delta: unchanged.
- Planning disposition: Nullable Engine/control generation, status/admission/FD and independent drain union.

## `dev/tests/engine/handoff_test.mm` — S4a

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `846d8510853077f0294eaff9089025cfa0dd5382` / `5fe737f032873ca7c25b9327d7780b1c0eb5fe2b` / `cf27e39294b39305bc4fc02ddd89fe307e2f6bf0`.
- Captured worktree blob: `6b15a3642005c6bf85e0b4fc490a5cd3c2800969`.
- Battery delta: L388 void outstandingAreCounted(MetalBackend &backend) {; L440 outstandingAreCounted(backend);.
- Upstream delta: L287 removed: // the time it took over each, less the notices' delays, and no longer than the command.; L296 const std::optional<ane::Handoff::Ran> ran = handoff.finish();.
- Planning disposition: Target execution/serialization formats and Battery ownership, integrity and retirement.

## `dev/tests/engine/kv_page_tier_host_test.cpp` — S2

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `bb38f938b36c0f155b6b44ad39973cb01de2b89f` / `b842f14769326daeb52a1dd6d4deccc31e6f2a64` / `152e543114729e08ccf11fb45b198c9c79576efa`.
- Captured worktree blob: `4404b05fd3ce2fb74494422d48ddfcc557f7667d`.
- Battery delta: L163 void retainedIoNamesTheTierItsCallerOwes(const std::shared_ptr<model::SsdReaders> &readers, kv::Layout layout) {; L216 retainedIoNamesTheTierItsCallerOwes(readers, layout);.
- Upstream delta: L84 slots.push_back(tier.acquireSlot(pages.form(page), cached));; L99 restores.push_back(tier.restore(tier.acquireSlot(kv::PageForm::Full, cached), 2 * kPages, {}));; L118 void formsCountWhatTheyStore(const std::shared_ptr<model::SsdReaders> &readers, kv::Layout layout) {; L195 slots.push_back(tier.acquireSlot(kv::PageForm::Full, cached));; +2 additional hunks.
- Planning disposition: Host ownership, retained cache and page-form/state policy union; preserve caller and fixture predicates.

## `dev/tests/engine/memory_governor_test.cpp` — S2

- Classification: Battery exact / upstream unchanged.
- Tree blob IDs (base / Battery / upstream): `4b3ba0f22d52fe0a26fd1fa0e2283ad87bd46e76` / `a79f3db30827e508437838dffd3f524b265d46e5` / `4b3ba0f22d52fe0a26fd1fa0e2283ad87bd46e76`.
- Captured worktree blob: `a79f3db30827e508437838dffd3f524b265d46e5`.
- Battery delta: L5 #include "engine/Engine.hpp"; L7 #include "engine/ResourceDomainLease.hpp"; L13 #include <future>; L20 #include <thread>; +5 additional hunks.
- Upstream delta: unchanged.
- Planning disposition: Host ownership, retained cache and page-form/state policy union; preserve caller and fixture predicates.

## `dev/tests/engine/memory_ledger_test.cpp` — S2

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `db3f310dda8073561e2c0870ded55af494078454` / `019ff482df15e4060ac14cebcf7b172c8349f8af` / `98a0db8a85b6b57fb4790cb35be3d72a20f69c2e`.
- Captured worktree blob: `a3f10582d66639cd73159c0048975814ddd6a1d5`.
- Battery delta: L294 const MemoryGovernorSnapshot snapshot = fixture.governor->publishSnapshot();; L324 const MemoryGovernorSnapshot snapshot = fixture.governor->publishSnapshot();; L568 void testSnapshotDoesNotAdvanceHostHysteresis() {; L2376 const MemoryLedger::CountChecks checks = fixture.governor->publishSnapshot().countChecks;; +2 additional hunks.
- Upstream delta: L862 {.units = true, .waitsForWrites = true, .waitsForLandings = true, .inUse = false, .certainReuse = Reuse::All,; L875 {"the host with a deficit for its margin alone", rights({.cls = ClaimClass::Host}),; L877 .reserves = Reserves::None, .rebuiltPools = true, .storeAboveFloor = false, .passCommand = false,; L897 {.units = true, .waitsForWrites = false, .waitsForLandings = false, .inUse = false, .certainReuse = Reuse::All,.
- Planning disposition: Host ownership, retained cache and page-form/state policy union; preserve caller and fixture predicates.

## `dev/tests/engine/memory_snapshot_publication_test.cpp` — S2

- Classification: Battery exact / upstream unchanged.
- Tree blob IDs (base / Battery / upstream): `-` / `64294cef0a36fada4f419b1da28e20bbfc69b9af` / `-`.
- Captured worktree blob: `64294cef0a36fada4f419b1da28e20bbfc69b9af`.
- Battery delta: new file.
- Upstream delta: no captured bytes.
- Planning disposition: Host ownership, retained cache and page-form/state policy union; preserve caller and fixture predicates.

## `dev/tests/engine/metal_backend_test.mm` — S4a

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `7f22ffab8051074ecd0fc1d4721861def9e7731c` / `4560c618aebd6790a1b9ae1c26a3002e9aac7caa` / `ee3196e8d879d48e00627b60fce608249f7ebd8f`.
- Captured worktree blob: `b5bafaa8748efddb9bfb25ab2a98d9b76116cd08`.
- Battery delta: L4 #include "../../../runtime/engine/ResourceDomainLease.hpp"; L2905 void callbackRetirementReceipt(const std::string &metallibPath) {; L3223 void resourceDomainAuthority(const std::string &metallibPath) {; L3800 {"callbackRetirementReceipt", [] { callbackRetirementReceipt(metallib); }},.
- Upstream delta: L2395 void commandInTwoParts(const std::string &metallibPath) {; L2415 removed: // or none for the work after its host step) releases the submission.; L2581 MetalBackend backend(metallibPath);; L3514 {"commandInTwoParts", [] { commandInTwoParts(metallib); }},.
- Planning disposition: Target execution/serialization formats and Battery ownership, integrity and retirement.

## `dev/tests/engine/model_configuration_test.mm` — S4b

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `f71beb6e00b514d43840033123c9e6e25e94c496` / `c84d2e4bd1051c880408473471df275e16839473` / `930d800b20347dfaafe181456be5e3c7aa4c1fad`.
- Captured worktree blob: `27872bbb6d6e47edefe6418e16dcc4273f621d83`.
- Battery delta: L288 {&SourceModel::draft, R"("sliding_window": 2048,)", "",.
- Upstream delta: L294 {&SourceModel::draft, R"("num_target_layers": 64)", R"("num_target_layers": 65)",; L322 removed: // module's own entry name affine 2, 3, 4, 5, 6 or 8 bits in groups of 32, 64; L325 removed: // 32, nvfp4 4 and 16) when it omits them, as MLX loads it. The entry false,; L379 removed: // An entry of only its mode: mxfp4, 4-bit in groups of 32.; +22 additional hunks.
- Planning disposition: Retained/disposable residency, target options and compatibility, private recovery/adoption.

## `dev/tests/engine/native_arguments_test.cpp` — S4b

- Classification: conflict.
- Tree blob IDs (base / Battery / upstream): `f536382c8b2ba05b89fc4bd7f50a06de1d761af7` / `29fe1966a182b890cad679c0222c7d5ec831ddbf` / `004b2215026752efd5f36425efb40902b5109aa1`.
- Captured worktree blob: `26598c25ff5b4fc832d2a0d4c8984b530878e24e`.
- Battery delta: L107 {"pause_on_battery", [](NativeArguments &read) { read.pauseOnBattery = true; }},; L215 read.verifyRows == meant.verifyRows && read.int8Activations == meant.int8Activations &&; L283 void testPauseOnBattery() {; L445 testPauseOnBattery();.
- Upstream delta: L156 {"recalibrate_ane", [](NativeArguments &read) { read.recalibrateAne = true; }},; L163 {"max_concurrent_requests", [](NativeArguments &read) { read.lanes = 8; }},; L168 {"cached_states_exact", [](NativeArguments &read) { read.exactCachedStates = true; }},; L212 read.exactCachedStates == meant.exactCachedStates &&; +5 additional hunks.
- Planning disposition: Retained/disposable residency, target options and compatibility, private recovery/adoption.
- Conflict stage IDs (1/2/3): `f536382c8b2ba05b89fc4bd7f50a06de1d761af7`, `004b2215026752efd5f36425efb40902b5109aa1`, `29fe1966a182b890cad679c0222c7d5ec831ddbf`.

## `dev/tests/engine/native_command_golden.txt` — S4b

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `450b383c11752e0e0048b9368cd8f3343f76bc94` / `a45669cd5bba40455463e2e6474475ca571abc53` / `7ad43ecf06a664358ebc6fdb5bee0c5e145341ee`.
- Captured worktree blob: `5fe8e19ad21b2583b7f349902c0d15ad463ed5ff`.
- Battery delta: L48 pause_on_battery | --pause-on-battery | auto auto --pause-on-battery.
- Upstream delta: L31 recalibrate_ane | --recalibrate-ane | auto auto --ane-calibration again; L36 max_concurrent_requests | --max-concurrent-requests 8 | auto auto --max-concurrent-requests 8; L40 cached_states_exact | --cached-states exact | auto auto --cached-states exact.
- Planning disposition: Retained/disposable residency, target options and compatibility, private recovery/adoption.

## `dev/tests/engine/native_fd_transport_test.cpp` — S3

- Classification: Battery exact / upstream unchanged.
- Tree blob IDs (base / Battery / upstream): `310f2cc9586728f4a10c2bad9eb924cf5f57d3e2` / `c97c7b44b84761c63f30f37d8e79fa1895faee42` / `310f2cc9586728f4a10c2bad9eb924cf5f57d3e2`.
- Captured worktree blob: `c97c7b44b84761c63f30f37d8e79fa1895faee42`.
- Battery delta: L17 #include <sys/ioctl.h>; L21 #include <algorithm>; L26 #include <condition_variable>; L87 test::RetainedPersistence persistence{resources};; +10 additional hunks.
- Upstream delta: unchanged.
- Planning disposition: Nullable Engine/control generation, status/admission/FD and independent drain union.

## `dev/tests/engine/native_lifecycle_ledger_test.cpp` — S3

- Classification: Battery exact / upstream unchanged.
- Tree blob IDs (base / Battery / upstream): `-` / `6a05988d332f7e024693450c9c2ec5cdb84a9d09` / `-`.
- Captured worktree blob: `6a05988d332f7e024693450c9c2ec5cdb84a9d09`.
- Battery delta: new file.
- Upstream delta: no captured bytes.
- Planning disposition: Nullable Engine/control generation, status/admission/FD and independent drain union.

## `dev/tests/engine/native_loop_battery_test.cpp` — S3

- Classification: Battery exact / upstream unchanged.
- Tree blob IDs (base / Battery / upstream): `-` / `46c0cabd55fc0852b530375c428cb7021cf78da3` / `-`.
- Captured worktree blob: `46c0cabd55fc0852b530375c428cb7021cf78da3`.
- Battery delta: new file.
- Upstream delta: no captured bytes.
- Planning disposition: Nullable Engine/control generation, status/admission/FD and independent drain union.

## `dev/tests/engine/native_loop_test_main.cpp` — S3

- Classification: Battery exact / upstream unchanged.
- Tree blob IDs (base / Battery / upstream): `251ca5c05bb0d70f32ae8a658fac9a6b064a2836` / `20fe313f6644da9edd87c6ee34fc7ac82919a8e7` / `251ca5c05bb0d70f32ae8a658fac9a6b064a2836`.
- Captured worktree blob: `20fe313f6644da9edd87c6ee34fc7ac82919a8e7`.
- Battery delta: L9 std::span<const test::TestCase> batteryTests();; L14 const test::TestGroup groups[] = {.
- Upstream delta: unchanged.
- Planning disposition: Nullable Engine/control generation, status/admission/FD and independent drain union.

## `dev/tests/engine/native_loop_weights_test.cpp` — S3

- Classification: Battery exact / upstream unchanged.
- Tree blob IDs (base / Battery / upstream): `561427156ae58e913dcaf7b45d4d4720c5d2cd29` / `8942f6bf8f12a6e234a87375a963871fe65db053` / `561427156ae58e913dcaf7b45d4d4720c5d2cd29`.
- Captured worktree blob: `8942f6bf8f12a6e234a87375a963871fe65db053`.
- Battery delta: L637 test::RetainedPersistence persistence{cache};; L651 metal::kResidencyKeepAliveSeconds, cache, persistence, executor,; L653 test::readyStatusJson, protocol::ProtocolLimits{});.
- Upstream delta: unchanged.
- Planning disposition: Nullable Engine/control generation, status/admission/FD and independent drain union.

## `dev/tests/engine/native_loop_wire_test.cpp` — S3

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `0335a351b10910d50d90f06ba3e99dd418dc1204` / `90101bfa821173b4580666a076c89773c444478c` / `59f5fbbba861061f036e5b731a0b1b217a2e14a6`.
- Captured worktree blob: `ed8e5e273b11ef39a1d7c14f866c73302db34bd4`.
- Battery delta: L3 #include "TestCache.hpp"; L665 removed: // The loop refuses a config without the weights the bootstrap always gives; L671 test::RetainedPersistence persistence{cache};; L674 config.unixMicros = {};; +3 additional hunks.
- Upstream delta: L852 image.imagePixels.assign(image.imageSpans[0].pixelBytes(splash::ops::kImagePatchPixels), 1);; L1206 protocol::MaskResponseFrame response{7, asked->maskRequestId, {1, 0, 0}, {}};; L1245 protocol::MaskResponseFrame rows{7, verify->maskRequestId, {}, {}};.
- Planning disposition: Nullable Engine/control generation, status/admission/FD and independent drain union.

## `dev/tests/engine/native_main_test.mm` — S4b

- Classification: Battery exact / upstream unchanged.
- Tree blob IDs (base / Battery / upstream): `-` / `55132c00eff2fdb9d0a61d30b61b28bfa9271860` / `-`.
- Captured worktree blob: `55132c00eff2fdb9d0a61d30b61b28bfa9271860`.
- Battery delta: new file.
- Upstream delta: no captured bytes.
- Planning disposition: Retained/disposable residency, target options and compatibility, private recovery/adoption.

## `dev/tests/engine/persistent_cache_test.cpp` — S3

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `989c75ff761b21399eb23e42b5a9b9c64ad51b45` / `7b72dd27da14e0197c0bd666f3d06ef2c2bf74b6` / `92b42683ff24b39caac3f2e8aef4bfdf4615d302`.
- Captured worktree blob: `aad9a9f29856bafc8f2c8240c66801148b9901f7`.
- Battery delta: L3 #include "TestMetalMemory.hpp"; L13 #include "engine/NativeRuntime.hpp"; L1131 class PersistenceEvents final : public EngineEventSink {; L1717 void testSuspendedPersistenceFollowsTheAuthority() {; +2 additional hunks.
- Upstream delta: L120 bool windowed;; L126 : tier(persistent), windowed(window.has_value()), cache(pool, &tier, std::move(budget), spill, window) {; L179 removed: // Takes back what an earlier process's tier recorded.; L185 for (const auto &label : kv) {; +7 additional hunks.
- Planning disposition: Nullable Engine/control generation, status/admission/FD and independent drain union.

## `dev/tests/engine/pressure_serving_test.mm` — S4b

- Classification: Battery exact / upstream unchanged.
- Tree blob IDs (base / Battery / upstream): `e0b82b0f3f180906bae3ef7d053611dafdc9bac6` / `10db622c779ddf7911c115398f915af96d9d88d5` / `e0b82b0f3f180906bae3ef7d053611dafdc9bac6`.
- Captured worktree blob: `10db622c779ddf7911c115398f915af96d9d88d5`.
- Battery delta: L92 [[nodiscard]] MemoryGovernorSnapshot memory() { return resources().memoryGovernor().publishSnapshot(); }.
- Upstream delta: unchanged.
- Planning disposition: Retained/disposable residency, target options and compatibility, private recovery/adoption.

## `dev/tests/engine/protocol_golden.txt` — S1

- Classification: conflict.
- Tree blob IDs (base / Battery / upstream): `f569587cabd1d46598416f73606c3f1b3cb93ff5` / `e7ad5f9e1f6d6b51e89d09bf496b2be0103d10d4` / `47a12b8d9ac56b083a3a4e4231535ab9c062481c`.
- Captured worktree blob: `c231faa18cea43a25c1b2022bbae4302a18430bb`.
- Battery delta: L11 request 53504c480e0001008e00000000000000efcdab89674523010001008098281765060040a5ae0200000000008000000500000000000000cdcc4c3f3; L23 ready 53504c480e0000011d0000000000000004000000000008000000ca03000900000002000000ecc80300eec80300.
- Upstream delta: L11 request 53504c48100001009200000000000000efcdab89674523010001008098281765060040a5ae0200000000008000000500000000000000cdcc4c3f3; L23 ready 53504c48100000011d0000000000000004000000000008000000ca03000900000002000000ecc80300eec80300.
- Planning disposition: Wire capability union, coordinated codec/golden/registration changes.
- Conflict stage IDs (1/2/3): `f569587cabd1d46598416f73606c3f1b3cb93ff5`, `47a12b8d9ac56b083a3a4e4231535ab9c062481c`, `e7ad5f9e1f6d6b51e89d09bf496b2be0103d10d4`.

## `dev/tests/engine/protocol_test.cpp` — S1

- Classification: conflict.
- Tree blob IDs (base / Battery / upstream): `0a179e6a195a6ff8f36bce7a65f5810aeca61118` / `d0778087804d24dd862cb6bdb1442bb6839b7d37` / `f17ab7377fabf77f1308e6dc0b4e3e3c8c1f6d2f`.
- Captured worktree blob: `dedba32745d8323ed6a6246d2f2ecb8159d8af17`.
- Battery delta: L264 {"start", StartEvent{91, 2, 4096, 8192}},; L337 const auto &ready = golden.at("ready");; L673 for (uint16_t oldVersion : {uint16_t{12}, uint16_t{13}}) {; L1072 void testDetachedLifecycleStatusRoundTrip() {; +2 additional hunks.
- Upstream delta: L30 using splash::kNoMaskParent;; L77 constexpr size_t headTokens = thinkingBudget + 12;; L182 request.headTokens = 2;; L193 {1, 1, 2, 2, 0x1111222233334444ULL, 0x5555666677778888ULL, 30, 28}};; +13 additional hunks.
- Planning disposition: Wire capability union, coordinated codec/golden/registration changes.
- Conflict stage IDs (1/2/3): `0a179e6a195a6ff8f36bce7a65f5810aeca61118`, `f17ab7377fabf77f1308e6dc0b4e3e3c8c1f6d2f`, `d0778087804d24dd862cb6bdb1442bb6839b7d37`.

## `dev/tests/engine/qwen_state_storage_test.mm` — S4a

- Classification: conflict.
- Tree blob IDs (base / Battery / upstream): `9f8cd991f251fc51d73c9771c65a800daeec36c1` / `bfb6910e699ba2c6ac79a9c3a8f203a72e30d961` / `7dda21b65966e02cf8a7ef4222bdc3c4c91cbd59`.
- Captured worktree blob: `34c0e0467fbd7d8b1cc1d293ba36ae60fdee9498`.
- Battery delta: L3 #include "engine/Cache.hpp"; L7 #include "TestImmediateTicket.hpp"; L35 #include <set>; L114 std::set<int> unlinkedRegularDescriptors() {; +7 additional hunks.
- Upstream delta: L1 #include "ChainRows.hpp"; L7 #include "tests/engine/StateCodecReference.hpp"; L24 #include <deque>; L100 void fillState(const model::GdnParityBuffers &cell, const model::GdnStateLayout &layout, uint64_t seed) {; +51 additional hunks.
- Planning disposition: Target execution/serialization formats and Battery ownership, integrity and retirement.
- Conflict stage IDs (1/2/3): `9f8cd991f251fc51d73c9771c65a800daeec36c1`, `7dda21b65966e02cf8a7ef4222bdc3c4c91cbd59`, `bfb6910e699ba2c6ac79a9c3a8f203a72e30d961`.

## `dev/tests/engine/resource_domain_governor_scope_test.cpp` — S2

- Classification: Battery exact / upstream unchanged.
- Tree blob IDs (base / Battery / upstream): `-` / `1ebc8aa31a7c4ceee476e463de9803b1692179c3` / `-`.
- Captured worktree blob: `1ebc8aa31a7c4ceee476e463de9803b1692179c3`.
- Battery delta: new file.
- Upstream delta: no captured bytes.
- Planning disposition: Host ownership, retained cache and page-form/state policy union; preserve caller and fixture predicates.

## `dev/tests/engine/runtime_bootstrap_test.mm` — S4b

- Classification: conflict.
- Tree blob IDs (base / Battery / upstream): `d484d2ab885db12e1e6d7a39fb8f70974d7d7ce3` / `298984c2b48d245d773e20af97796bbbd734b07f` / `c87ad8afd91998026c6297e26f819b09a4cf9464`.
- Captured worktree blob: `34825f6b18fd2500c799f2c811d3c6adc616316f`.
- Battery delta: L1 #include "ProtocolPeer.hpp"; L11 #include "TestStatus.hpp"; L40 #include <cstdio>; L42 #include <future>; +31 additional hunks.
- Upstream delta: L9 #include "ane/Program.hpp"; L84 ActualMemoryReport validActual(const EngineMemoryPlan &plan,; L94 actual.kvAllocatedBytes = kvBytes.value_or(budget.kvExtentBytes);; L146 std::optional<std::string> provideMask(uint64_t, std::span<const uint32_t>,; +9 additional hunks.
- Planning disposition: Retained/disposable residency, target options and compatibility, private recovery/adoption.
- Conflict stage IDs (1/2/3): `d484d2ab885db12e1e6d7a39fb8f70974d7d7ce3`, `c87ad8afd91998026c6297e26f819b09a4cf9464`, `298984c2b48d245d773e20af97796bbbd734b07f`.

## `dev/tests/engine/runtime_metrics_test.cpp` — S3

- Classification: Battery exact / upstream unchanged.
- Tree blob IDs (base / Battery / upstream): `bdcafd0f74f87411b70fc2ccbfd9861b40b57030` / `28f8e5e940eb2522b69969fae7141a788a8a45e8` / `bdcafd0f74f87411b70fc2ccbfd9861b40b57030`.
- Captured worktree blob: `28f8e5e940eb2522b69969fae7141a788a8a45e8`.
- Battery delta: L97 WriteBehind persistence(cache);; L100 Engine engine(test::engineConfig(), cache, persistence, model, events);.
- Upstream delta: unchanged.
- Planning disposition: Nullable Engine/control generation, status/admission/FD and independent drain union.

## `dev/tests/engine/runtime_resources_test.mm` — S4b

- Classification: conflict.
- Tree blob IDs (base / Battery / upstream): `e9646e55504592103282e4ec6ea034f90ce97040` / `c15f87b5ba14e54ef0218b1728c2a2a34e2647c3` / `4a8b8ecd59fab6381a84bcc5548d3a3908af0695`.
- Captured worktree blob: `61fbeddcca085b1a9f5fae4cf68874ffb52bcaee`.
- Battery delta: L5 #include "TestWriterPort.hpp"; L32 #include <condition_variable>; L48 #include <type_traits>; L132 static_assert(std::is_same_v<decltype(RuntimeResources::create(; +19 additional hunks.
- Upstream delta: L133 removed: // (kvCapacityPagesFor), less the runway among the floors. A part loads whole; L146 const uint64_t index = kv::kPageTokens * model::kLookupIndexTokenBytes;; L152 removed: // refuses a byte less. One load plans the arenas of either: those of streamed; L167 removed: const ops::ExecutionPlans operators(backend.capabilities(), ops::Int8Activations::On);; +56 additional hunks.
- Planning disposition: Retained/disposable residency, target options and compatibility, private recovery/adoption.
- Conflict stage IDs (1/2/3): `e9646e55504592103282e4ec6ea034f90ce97040`, `4a8b8ecd59fab6381a84bcc5548d3a3908af0695`, `c15f87b5ba14e54ef0218b1728c2a2a34e2647c3`.

## `dev/tests/engine/runtime_status_test.cpp` — S3

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `eefd49ccd92a0eeb4b8b79168a2194ae02ae6920` / `5dc228559556eccd0079277b230395e8829f0307` / `063f2ccefda72e8083972b73a652c57a0069fd82`.
- Captured worktree blob: `fe3697fb16e8f45caa378b1828b36752bb070f89`.
- Battery delta: L29 using splash::test::rejects;; L1091 LifecycleStatusSnapshot liveLifecycle(uint32_t effectiveContext,; L1769 testDetachedLifecycleValues();.
- Upstream delta: L152 engine.resources.kvTier.writeRate = {.hourBytes = 16384, .dayBytes = 65536};; L318 executorTelemetry.idleCachedCells = 4;; L488 resident.sample.engine.resources.kvTier.offReason =; L773 experts.uses[0].readBytes = 27000;; +2 additional hunks.
- Planning disposition: Nullable Engine/control generation, status/admission/FD and independent drain union.

## `dev/tests/engine/slot_file_test.cpp` — S4a

- Classification: conflict.
- Tree blob IDs (base / Battery / upstream): `f2062f9674017bf1631853286e1ce34a5946d71d` / `48ea5b991c43fd933f7e863dd6c1230c0b4a835d` / `aac0c0bd69f5ff41727669d5a2c528949a015d62`.
- Captured worktree blob: `1e760d6e287e0f7fde76d8225d3c8fd10ace2886`.
- Battery delta: L24 #include <iterator>; L26 #include <set>; L64 static std::set<int> unlinkedRegularDescriptors() {; L695 static void testTruncatedCompletedSlotIsRejected() {; +2 additional hunks.
- Upstream delta: L3 #include "TestFiles.hpp"; L14 #include <cstdarg>; L53 static std::atomic<bool> refusingPunches{false};; L85 using splash::test::dataBytes;; +50 additional hunks.
- Planning disposition: Target execution/serialization formats and Battery ownership, integrity and retirement.
- Conflict stage IDs (1/2/3): `f2062f9674017bf1631853286e1ce34a5946d71d`, `aac0c0bd69f5ff41727669d5a2c528949a015d62`, `48ea5b991c43fd933f7e863dd6c1230c0b4a835d`.

## `dev/tests/engine/weight_images_writer_test.cpp` — S4a

- Classification: Battery exact / upstream unchanged.
- Tree blob IDs (base / Battery / upstream): `-` / `9e8097e615da72a9461d3634ce0f3b3dc0c4bd75` / `-`.
- Captured worktree blob: `9e8097e615da72a9461d3634ce0f3b3dc0c4bd75`.
- Battery delta: new file.
- Upstream delta: no captured bytes.
- Planning disposition: Target execution/serialization formats and Battery ownership, integrity and retirement.

## `dev/tests/engine/weight_residency_test.cpp` — S2

- Classification: Battery exact / upstream unchanged.
- Tree blob IDs (base / Battery / upstream): `2901e3ea36e80eb5dc913040406129f466429922` / `7c085b61dcf277bac1eb686aef7cc50c7120b9fa` / `2901e3ea36e80eb5dc913040406129f466429922`.
- Captured worktree blob: `7c085b61dcf277bac1eb686aef7cc50c7120b9fa`.
- Battery delta: L220 void testWriterRetirementForwardedThroughComposite() {; L259 {"testWriterRetirementForwardedThroughComposite", testWriterRetirementForwardedThroughComposite},.
- Upstream delta: unchanged.
- Planning disposition: Host ownership, retained cache and page-form/state policy union; preserve caller and fixture predicates.

## `dev/tests/engine/writer_authority_test.cpp` — S4a

- Classification: Battery exact / upstream unchanged.
- Tree blob IDs (base / Battery / upstream): `-` / `e574440d1c0d1284cd5db2ac26bd16f1b061e01d` / `-`.
- Captured worktree blob: `e574440d1c0d1284cd5db2ac26bd16f1b061e01d`.
- Battery delta: new file.
- Upstream delta: no captured bytes.
- Planning disposition: Target execution/serialization formats and Battery ownership, integrity and retirement.

## `dev/tests/evidence/baseline-a8a74e6.md` — S6

- Classification: historical evidence omitted.
- Tree blob IDs (base / Battery / upstream): `-` / `e24be9596bebd5ea75405740654996af32a820f3` / `-`.
- Captured worktree blob: `-`.
- Battery delta: new file.
- Upstream delta: no captured bytes.
- Planning disposition: Historical evidence, integration, architecture and full gates; no prior result counts as current execution.

## `dev/tests/evidence/battery-161-native-parity-closeout.md` — S6

- Classification: historical evidence omitted.
- Tree blob IDs (base / Battery / upstream): `-` / `08339e86ff21b0537e282d03ae9d974526dc7fce` / `-`.
- Captured worktree blob: `-`.
- Battery delta: new file.
- Upstream delta: no captured bytes.
- Planning disposition: Historical evidence, integration, architecture and full gates; no prior result counts as current execution.

## `dev/tests/evidence/bootstrap-fd-161-integration.md` — S6

- Classification: historical evidence omitted.
- Tree blob IDs (base / Battery / upstream): `-` / `a5d6d347214f2f5071df0a2e1b56879ce0cae9a0` / `-`.
- Captured worktree blob: `-`.
- Battery delta: new file.
- Upstream delta: no captured bytes.
- Planning disposition: Historical evidence, integration, architecture and full gates; no prior result counts as current execution.

## `dev/tests/evidence/compatibility-axes.md` — S6

- Classification: historical evidence omitted.
- Tree blob IDs (base / Battery / upstream): `-` / `69aba136d29192a5f407b88aed505fdd35569893` / `-`.
- Captured worktree blob: `-`.
- Battery delta: new file.
- Upstream delta: no captured bytes.
- Planning disposition: Historical evidence, integration, architecture and full gates; no prior result counts as current execution.

## `dev/tests/evidence/disabled-mode-baseline.md` — S6

- Classification: historical evidence omitted.
- Tree blob IDs (base / Battery / upstream): `-` / `cafaa61d5c5a7a8b829832e1c2dcd195a3539b1d` / `-`.
- Captured worktree blob: `-`.
- Battery delta: new file.
- Upstream delta: no captured bytes.
- Planning disposition: Historical evidence, integration, architecture and full gates; no prior result counts as current execution.

## `dev/tests/evidence/splash-161-integration-preflight.md` — S6

- Classification: historical evidence omitted.
- Tree blob IDs (base / Battery / upstream): `-` / `b8b4a42beb0aa6e86e41554dc018ca32aaef3837` / `-`.
- Captured worktree blob: `-`.
- Battery delta: new file.
- Upstream delta: no captured bytes.
- Planning disposition: Historical evidence, integration, architecture and full gates; no prior result counts as current execution.

## `dev/tests/install/test_launcher.py` — S5

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `ab014aac906ab87f015847f37ea809ee96265216` / `0d451a205e633345bbb3cb9436fa49a869aa36f9` / `5a22025e1cae6409c9375329afa6dcbaec5f03a4`.
- Captured worktree blob: `3f10fc59665b6fa30fcbf2f08561912596a376a0`.
- Battery delta: L1 import argparse; L79 def test_kv_format_is_an_explicit_load_option(self):.
- Upstream delta: L26 from server import serve_options, serve_record; L67 "SPLASH_REASONING_EFFORT",; L204 "host": "127.0.0.1",; L325 "host": "unix:/tmp/splash.sock",; +7 additional hunks.
- Planning disposition: Public serving/Swift/CLI union with effective capacity, passive readiness and exact fixture assertions.

## `dev/tests/integration/README.md` — S6

- Classification: Battery exact / upstream unchanged.
- Tree blob IDs (base / Battery / upstream): `-` / `f121d6644fed2763a3d60415f048b575e44b367a` / `-`.
- Captured worktree blob: `f121d6644fed2763a3d60415f048b575e44b367a`.
- Battery delta: new file.
- Upstream delta: no captured bytes.
- Planning disposition: Historical evidence, integration, architecture and full gates; no prior result counts as current execution.

## `dev/tests/integration/full_server_recovery.py` — S6

- Classification: Battery exact / upstream unchanged.
- Tree blob IDs (base / Battery / upstream): `-` / `39f90f636ad6b9b605a65e8bc641a4252ebaa2cb` / `-`.
- Captured worktree blob: `39f90f636ad6b9b605a65e8bc641a4252ebaa2cb`.
- Battery delta: new file.
- Upstream delta: no captured bytes.
- Planning disposition: Historical evidence, integration, architecture and full gates; no prior result counts as current execution.

## `dev/tests/integration/test_full_server_recovery.py` — S6

- Classification: Battery exact / upstream unchanged.
- Tree blob IDs (base / Battery / upstream): `-` / `76fb7e912c98584e774d7ed33edfacdfe14287ef` / `-`.
- Captured worktree blob: `76fb7e912c98584e774d7ed33edfacdfe14287ef`.
- Battery delta: new file.
- Upstream delta: no captured bytes.
- Planning disposition: Historical evidence, integration, architecture and full gates; no prior result counts as current execution.

## `dev/tests/integration/test_power_source.hpp` — S6

- Classification: Battery exact / upstream unchanged.
- Tree blob IDs (base / Battery / upstream): `-` / `147901bf715c9de372e799b071d8a743c117f6aa` / `-`.
- Captured worktree blob: `147901bf715c9de372e799b071d8a743c117f6aa`.
- Battery delta: new file.
- Upstream delta: no captured bytes.
- Planning disposition: Historical evidence, integration, architecture and full gates; no prior result counts as current execution.

## `dev/tests/native_peer.py` — S1

- Classification: conflict.
- Tree blob IDs (base / Battery / upstream): `68d11d8c7ea0bc4454d6d92845a6dd343be5d9f8` / `07c25f5c2f391aceeef0020eee2a0b579b13f80f` / `c07ff14793f144c49940ab0557dcd0b33d092c77`.
- Captured worktree blob: `9ada8bb22d9cd46d31dc01147a8047b68893691d`.
- Battery delta: L49 "control_ready": True,; L105 "<QIII",.
- Upstream delta: L4 import array; L12 _REQUEST = struct.Struct("<QBBQQIIIffIffffQIIIQQIIII"); L91 "<QIIIBB",; L113 f"<QQII{len(event.simulation_tokens) + len(event.parents)}I",; +14 additional hunks.
- Planning disposition: Wire capability union, coordinated codec/golden/registration changes.
- Conflict stage IDs (1/2/3): `68d11d8c7ea0bc4454d6d92845a6dd343be5d9f8`, `c07ff14793f144c49940ab0557dcd0b33d092c77`, `07c25f5c2f391aceeef0020eee2a0b579b13f80f`.

## `dev/tests/server/test_chat_completions.py` — S5

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `4d33606afdb8120e64eb5b96ac73f9220e02c8b3` / `dd49f1633832124fc70e58e1a415acd8e573c75a` / `100899f07fc73feddafaa989089d2ae999b238c3`.
- Captured worktree blob: `2a38ea87f828cb96f0e9817be5452861e8e3b317`.
- Battery delta: L4 from unittest.mock import patch; L155 # This test exercises usage accounting, not status expiry. Keep its.
- Upstream delta: L17 def test_usage_says_what_the_request_reused(self):; L57 "prompt_tokens_details": {.
- Planning disposition: Public serving/Swift/CLI union with effective capacity, passive readiness and exact fixture assertions.

## `dev/tests/server/test_images.py` — S5

- Classification: conflict.
- Tree blob IDs (base / Battery / upstream): `313da86bd71805a0c3f3b1f709e0983f28c56fb2` / `c84c21860cd0dde6872f95afc35315da4530e052` / `a77126a979db41161c83581e9f533759136f77d0`.
- Captured worktree blob: `748f343c32c673bba0c0e94b2d97c33ba180b3df`.
- Battery delta: L355 served = engine_ready(1024).
- Upstream delta: L14 removed: from tokenizers import Tokenizer, models; L25 removed: engine_ready,; L34 removed: from server import frontend as request_frontend; L183 # Wrapped at 76 columns as `base64` on Linux writes it, unpadded or; +4 additional hunks.
- Planning disposition: Public serving/Swift/CLI union with effective capacity, passive readiness and exact fixture assertions.
- Conflict stage IDs (1/2/3): `313da86bd71805a0c3f3b1f709e0983f28c56fb2`, `a77126a979db41161c83581e9f533759136f77d0`, `c84c21860cd0dde6872f95afc35315da4530e052`.

## `dev/tests/server/test_json_responses.py` — S5

- Classification: Battery exact / upstream unchanged.
- Tree blob IDs (base / Battery / upstream): `53aa59702c141ea85e5fb6108b5c5af84f1586c1` / `3526fc278e404a52992a5636108a19c11b8683c7` / `53aa59702c141ea85e5fb6108b5c5af84f1586c1`.
- Captured worktree blob: `3526fc278e404a52992a5636108a19c11b8683c7`.
- Battery delta: L176 harness.backend.status(); L189 harness.backend.status(); L505 harness.backend.status(); L510 harness.backend.status(); +4 additional hunks.
- Upstream delta: unchanged.
- Planning disposition: Public serving/Swift/CLI union with effective capacity, passive readiness and exact fixture assertions.

## `dev/tests/server/test_native_backend.py` — S5

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `2b52c10d5d80f12b687ed1258bfe0de4ebe28c84` / `51879b5c69cd3852c755a9d27822bbf9ea7d663d` / `49ecf256a2f9028ab974d2f21f7e8642735b848d`.
- Captured worktree blob: `b14c070e5165e482dfa0ba4a0ec93677ddeec3c7`.
- Battery delta: L2 import copy; L4 import gc; L6 import json; L11 import tempfile; +22 additional hunks.
- Upstream delta: L76 def masks(self, simulation_tokens, parents):; L78 self.mask_calls.append((simulation_tokens, tuple(parents))); L81 return struct.pack(f"<{len(words)}I", *words), (); L216 event = wire.MaskRequestEvent(; +11 additional hunks.
- Planning disposition: Public serving/Swift/CLI union with effective capacity, passive readiness and exact fixture assertions.

## `dev/tests/server/test_prompt_progress.py` — S5

- Classification: Battery exact / upstream unchanged.
- Tree blob IDs (base / Battery / upstream): `d93b0ecce2c01392b58f2d1bf702c36da68c3d45` / `6d065da3db330e939799f4cecef6f455c4906662` / `d93b0ecce2c01392b58f2d1bf702c36da68c3d45`.
- Captured worktree blob: `6d065da3db330e939799f4cecef6f455c4906662`.
- Battery delta: L222 result._record_start(wire.StartEvent(1, 0, 1, 131_072)).
- Upstream delta: unchanged.
- Planning disposition: Public serving/Swift/CLI union with effective capacity, passive readiness and exact fixture assertions.

## `dev/tests/server/test_protocol_python.py` — S1

- Classification: conflict.
- Tree blob IDs (base / Battery / upstream): `d97690ca1742adba4e8e6066f84543ddf1c67ee1` / `c0a537b0a88894e9af712c6af578d522ac2c37d3` / `86772b303ae87833e89415f3a06cf62bd7100386`.
- Captured worktree blob: `d4710b490140a54001e2a59f71b4fd8143bb73c7`.
- Battery delta: L170 "start": p.StartEvent(91, 2, 4096, 8192),; L314 def test_start_capacity_validation(self):.
- Upstream delta: L42 "head_tokens",; L74 head_tokens=2,; L81 # Its own pixels 30 x 28 of the grid's 32 x 32, as protocol_test.cpp's.; L100 def example_inkling_image_request():; +14 additional hunks.
- Planning disposition: Wire capability union, coordinated codec/golden/registration changes.
- Conflict stage IDs (1/2/3): `d97690ca1742adba4e8e6066f84543ddf1c67ee1`, `86772b303ae87833e89415f3a06cf62bd7100386`, `c0a537b0a88894e9af712c6af578d522ac2c37d3`.

## `dev/tests/server/test_protocol_recovery.py` — S5

- Classification: Battery exact / upstream unchanged.
- Tree blob IDs (base / Battery / upstream): `fee0495bcd6589d72bd71259844fcb7410521c41` / `9b85bb0888e856b1050b4a2718c4568cbf30b20e` / `fee0495bcd6589d72bd71259844fcb7410521c41`.
- Captured worktree blob: `9b85bb0888e856b1050b4a2718c4568cbf30b20e`.
- Battery delta: L7 from dev.tests import native_peer; L15 from server.dialects import scoring as scoring_dialect; L478 def test_effective_context_limits_and_static_metadata(self):; L556 runtime = FakeRuntime().
- Upstream delta: unchanged.
- Planning disposition: Public serving/Swift/CLI union with effective capacity, passive readiness and exact fixture assertions.

## `dev/tests/server/test_request_lifetime.py` — S5

- Classification: conflict.
- Tree blob IDs (base / Battery / upstream): `8f9c1a61af47781c9b817ce1bae111e843040f19` / `d1c3b999bd52fb26e1d3e982784cbcc67569a12c` / `b3bcb4f56f6334948e7fcb9c415174ea3e1c68ac`.
- Captured worktree blob: `f31ba55aeda82302ffceee4b5fbfc3144fb208b6`.
- Battery delta: L110 process.send(wire.StartEvent(call.request_id, 0, 0, 131_072)); L226 process.send(wire.StartEvent(call.request_id, 0, 0, 131_072)); L282 process.send(wire.StartEvent(call.request_id, 0, 0, 131_072)).
- Upstream delta: L216 def masks(self, tokens, _parents):; L220 return b"\xff" * (8 * (len(tokens) + 1)), (); L227 process.send(wire.MaskRequestEvent(call.request_id, 88, 2, (), ())).
- Planning disposition: Public serving/Swift/CLI union with effective capacity, passive readiness and exact fixture assertions.
- Conflict stage IDs (1/2/3): `8f9c1a61af47781c9b817ce1bae111e843040f19`, `b3bcb4f56f6334948e7fcb9c415174ea3e1c68ac`, `d1c3b999bd52fb26e1d3e982784cbcc67569a12c`.

## `dev/tests/server/test_response_lifecycle.py` — S5

- Classification: Battery exact / upstream unchanged.
- Tree blob IDs (base / Battery / upstream): `3cc92e81872ab57eb5a87093928c730bc4a21a26` / `a42c2acd899626d13f8b8a53bd7090f0721baddb` / `3cc92e81872ab57eb5a87093928c730bc4a21a26`.
- Captured worktree blob: `a42c2acd899626d13f8b8a53bd7090f0721baddb`.
- Battery delta: L78 harness.backend.status(); L99 harness.backend.status(); L129 harness.backend.runtime.status_event = fixtures.native_peer.status_event(.
- Upstream delta: unchanged.
- Planning disposition: Public serving/Swift/CLI union with effective capacity, passive readiness and exact fixture assertions.

## `dev/tests/server/test_runtime.py` — S5

- Classification: conflict.
- Tree blob IDs (base / Battery / upstream): `d551f5bd371b687e8a9238d1fbd9bb9bc98caad0` / `1d8e593ac88e4f7ee313e87d1be5dd6c9191f6fa` / `787cbc84f34de1f2f7a61b9a7fc64eb688e2efa3`.
- Captured worktree blob: `ed9f141ad6c00c30bc216b2aeb1ff8f015e77d48`.
- Battery delta: L324 process.send(wire.StartEvent(call.request_id, 0, 0, 131_072)); L395 process.send(wire.StartEvent(call.request_id, 0, 0, 131_072)); L424 process.send(wire.StartEvent(call.request_id, 0, 0, 131_072)); L450 process.send(wire.StartEvent(call.request_id, 0, 0, 131_072)); +21 additional hunks.
- Upstream delta: L140 def test_start_spawns_the_engine_and_returns_before_its_ready(self):; L207 mask_provider=lambda event: (; L678 return array(; L701 process.send(; +14 additional hunks.
- Planning disposition: Public serving/Swift/CLI union with effective capacity, passive readiness and exact fixture assertions.
- Conflict stage IDs (1/2/3): `d551f5bd371b687e8a9238d1fbd9bb9bc98caad0`, `787cbc84f34de1f2f7a61b9a7fc64eb688e2efa3`, `1d8e593ac88e4f7ee313e87d1be5dd6c9191f6fa`.

## `dev/tests/server/test_serve_options.py` — S5

- Classification: conflict.
- Tree blob IDs (base / Battery / upstream): `24a2e5246eeee61fdb531211b1e250329658054d` / `aa786fe4c53b6c7028cef1f4cf3d592234225cc9` / `2cc55bd622ff5829adff9908f582aa74cae92fea`.
- Captured worktree blob: `616193098afc27b564a387757915f0871d9293ba`.
- Battery delta: L85 "--pause-on-battery": ([(["--pause-on-battery"], True)], []),; L427 def test_battery_flag_on_native_start_and_relaunch(self):.
- Upstream delta: L55 # An address, which the bind checks, or a UNIX socket's path, which; L58 "--host",; L73 "--sampling-default": values(; L83 "--reasoning-effort": (; +12 additional hunks.
- Planning disposition: Public serving/Swift/CLI union with effective capacity, passive readiness and exact fixture assertions.
- Conflict stage IDs (1/2/3): `24a2e5246eeee61fdb531211b1e250329658054d`, `2cc55bd622ff5829adff9908f582aa74cae92fea`, `aa786fe4c53b6c7028cef1f4cf3d592234225cc9`.

## `dev/tests/server/test_server_recovery.py` — S5

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `3f80bf1608a2d09e92044a364a7f0929c7ec3264` / `6773e00ebbbd1199afe4ee794e493566b4a3bdd6` / `f680876485142343a7c9f5576513a787bc46629d`.
- Captured worktree blob: `2a51e827d296ccfeb896eecfd59b072dbdc44c07`.
- Battery delta: L1 import base64; L22 ImagePadTokenizer,; L29 pdf_bytes,; L40 def ready_status(correlation_id=1):; +23 additional hunks.
- Upstream delta: L14 import transformers; L418 def test_the_follower_is_told_as_the_engine_fails_and_as_its_relaunch_serves(self):; L1323 transformers.AutoTokenizer,; L1337 mock.patch.object(api, "ConstraintFactory"),.
- Planning disposition: Public serving/Swift/CLI union with effective capacity, passive readiness and exact fixture assertions.

## `dev/tests/server/test_status_contract.py` — S5

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `50d32c9eb20ffccf3969436d9a99bc829dfe1c6d` / `89ab719db6e798fbf734024967df40f2cae5a8ad` / `be136fcf0fe147e9861cf1ac30901f9b7b95be2c`.
- Captured worktree blob: `57ebca3d8853864139874f9fbdc9fd69e8278ffc`.
- Battery delta: L58 if path[0] not in SERVER_SECTIONS; L174 actual = {key: snapshot[key] for key in ("capabilities", "transport")}.
- Upstream delta: L68 self.assertIn("splash_disk_spilled_kv_read_bytes_total 559600000", lines); L71 self.assertIn("splash_disk_written_last_hour_bytes 16384", lines); L414 "image_aspect": 200,.
- Planning disposition: Public serving/Swift/CLI union with effective capacity, passive readiness and exact fixture assertions.

## `dev/tests/server/test_text_completions.py` — S5

- Classification: Battery exact / upstream unchanged.
- Tree blob IDs (base / Battery / upstream): `a55f37c6d15e1328586eaaed168cfdbdc87a8583` / `0074e92e76c4662c31c64ff5e6b44a6d78b1ca2e` / `a55f37c6d15e1328586eaaed168cfdbdc87a8583`.
- Captured worktree blob: `0074e92e76c4662c31c64ff5e6b44a6d78b1ca2e`.
- Battery delta: L370 harness.backend.status().
- Upstream delta: unchanged.
- Planning disposition: Public serving/Swift/CLI union with effective capacity, passive readiness and exact fixture assertions.

## `dev/tests/server_fixtures.py` — S5

- Classification: conflict.
- Tree blob IDs (base / Battery / upstream): `6913e0f13847cf2c93339d0f9f488da31a715616` / `a69882ecb3c98ad5f78b9b2ddddc3e9e7355e6ed` / `7bd52d7c7bd110c5b3019772cbfa3e0b518fad21`.
- Captured worktree blob: `7108d6e807f7ac658f730625b773c40881f8a43e`.
- Battery delta: L69 whose plan holds that much announces: the runtime starts a new serving; L77 runtime.restart_count = getattr(runtime, "restart_count", 0) + 1; L485 def readiness(self):; L541 call.emit(; +8 additional hunks.
- Upstream delta: L37 from server.chat_format import FLINT, INKLING2, QWEN; L50 # announces in Ready (runtime/model/Qwen3_8.hpp, Flint.hpp, Inkling2Loop.hpp).; L54 INKLING2: (201_024, (200_006,)),; L254 def __call__(self, text, **kwargs):; +17 additional hunks.
- Planning disposition: Public serving/Swift/CLI union with effective capacity, passive readiness and exact fixture assertions.
- Conflict stage IDs (1/2/3): `6913e0f13847cf2c93339d0f9f488da31a715616`, `7bd52d7c7bd110c5b3019772cbfa3e0b518fad21`, `a69882ecb3c98ad5f78b9b2ddddc3e9e7355e6ed`.

## `dev/tests/tools/test_architecture.py` — S6

- Classification: Battery exact / upstream unchanged.
- Tree blob IDs (base / Battery / upstream): `9383e234af9aa553d81d7a07eccdb201ccef24a0` / `313b2d209f7ee1a40f95ef067473f9ab7e903024` / `9383e234af9aa553d81d7a07eccdb201ccef24a0`.
- Captured worktree blob: `313b2d209f7ee1a40f95ef067473f9ab7e903024`.
- Battery delta: L918 def test_historical_and_template_paths_do_not_hide_current_broken_links(self):.
- Upstream delta: unchanged.
- Planning disposition: Historical evidence, integration, architecture and full gates; no prior result counts as current execution.

## `dev/tests/tools/test_makefile.py` — S6

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `7aa694069eefa769e22cbc0de0bcd2ef77352398` / `822abf35c82ac8ed7c860deae1ed14603cc2adb7` / `dc935b27467e3c53b628e5e479b9b5d9543c3295`.
- Captured worktree blob: `54666d586bbac3d01bb927f71b586c070b1c9ab1`.
- Battery delta: L89 def test_metal_gate_runs_gpu_suites_in_order(self):.
- Upstream delta: L309 # One family's release-check also runs the persistent cache's.
- Planning disposition: Historical evidence, integration, architecture and full gates; no prior result counts as current execution.

## `dev/tools/check_architecture.py` — S6

- Classification: conflict.
- Tree blob IDs (base / Battery / upstream): `c5156c6c342ca3fd598f95daafc51cc6656db4d8` / `0563cb1fa1422249d4df3ce63686530f0b9adf35` / `a55e2c314d9c1d5433fd68a0d83581a2f7a3a9ba`.
- Captured worktree blob: `c947ba17f21b567ae7e4032f987c35883d1b9936`.
- Battery delta: L215 # These specific paths describe the pre-rebase checkout in the frozen Battery; L326 # Owner-approved Splash 1.6.1 with Battery baseline. The budget may only go; L497 continue.
- Upstream delta: L23 "attentionTiles",; L111 "model/Inkling2Loop.hpp",; L232 # owner raises it. 30,746 is 1.7.0's 30,594 and 152 more, for the SSD.
- Planning disposition: Historical evidence, integration, architecture and full gates; no prior result counts as current execution.
- Conflict stage IDs (1/2/3): `c5156c6c342ca3fd598f95daafc51cc6656db4d8`, `a55e2c314d9c1d5433fd68a0d83581a2f7a3a9ba`, `0563cb1fa1422249d4df3ce63686530f0b9adf35`.

## `runtime/ResourceAuthority.hpp` — S2

- Classification: Battery exact / upstream unchanged.
- Tree blob IDs (base / Battery / upstream): `-` / `9280f8c74281cc616ea4bce924ff166a03413498` / `-`.
- Captured worktree blob: `9280f8c74281cc616ea4bce924ff166a03413498`.
- Battery delta: new file.
- Upstream delta: no captured bytes.
- Planning disposition: Host ownership, retained cache and page-form/state policy union; preserve caller and fixture predicates.

## `runtime/ane/Handoff.hpp` — S4a

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `789cb1ec5b79d5236a2f8f6b7ef3385af6710abc` / `347b6fc6259f67ce9ef147909fd8266b1b36eec2` / `e8af6713f608d539c0c6f052473dcdb92c9b54d5`.
- Captured worktree blob: `23e48926e21d411eadb8802f275cbc628e2e7736`.
- Battery delta: L78 removed: // Whether the agent has reported every job it started, so that none of; L86 [[nodiscard]] uint32_t outstanding() const;.
- Upstream delta: L67 struct Ran final {; L74 [[nodiscard]] std::optional<Ran> finish();.
- Planning disposition: Target execution/serialization formats and Battery ownership, integrity and retirement.

## `runtime/ane/Handoff.mm` — S4a

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `8b692761c2471bccc86e24fc5482ddc0ebed511c` / `2f95bcb0e0c8479daa94431736b73fc1fcf2b74d` / `3d897ba3e488699a9712f9b1d37b6ea895b19b86`.
- Captured worktree blob: `0c3492b2f580d74c7fe639f931224c95f23b37d2`.
- Battery delta: L217 uint32_t Handoff::outstanding() const {.
- Upstream delta: L5 #include <algorithm>; L168 std::optional<Handoff::Ran> Handoff::finish() {; L183 std::optional<Ran> ran = Ran{};; L189 ran->total += job.ran;.
- Planning disposition: Target execution/serialization formats and Battery ownership, integrity and retirement.

## `runtime/ane/Program.hpp` — S4a

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `2d21ed8e031d4bac32c13ffa93abd8f9e9a078ac` / `fa924d0f88b10778cef5ed3b944c39df34ecac49` / `a1cc205687cfa1b7c6c4b4ce001befcf0d2c5844`.
- Captured worktree blob: `ceeaffd77d45821ed5ed4fddd70ca8cb8963a7e3`.
- Battery delta: L69 [[nodiscard]] uint32_t serviceQueueWork() noexcept;.
- Upstream delta: L64 public:; L156 removed: // clears the cache directory, or when it cannot be read.; L168 bool remember(std::string_view key, std::string_view line) noexcept;.
- Planning disposition: Target execution/serialization formats and Battery ownership, integrity and retirement.

## `runtime/ane/Program.mm` — S4a

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `3840533cc9e0d5f71146ed3e892bad230740e272` / `81a25835ad0bc67b5eee1282cf38b7f56338181a` / `3f76cd7fdb17612eff4d4db171765a3a0a9457aa`.
- Captured worktree blob: `5d1a9c6413127ea35f0d93c425a7926aa175b106`.
- Battery delta: L186 std::atomic<uint32_t> serviceWorkOwed{0};; L221 class ServiceSeat final {; L264 ++serviceWorkOwed;; L266 ServiceSeat seat;; +4 additional hunks.
- Upstream delta: L103 constexpr unsigned kQos = QOS_CLASS_USER_INITIATED;; L108 throw Refused(std::string("ANE ") + what + " failed" +; L847 bool remember(std::string_view key, std::string_view line) noexcept {; L851 return true;; +1 additional hunks.
- Planning disposition: Target execution/serialization formats and Battery ownership, integrity and retirement.

## `runtime/engine/Bootstrap.hpp` — S4b

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `04f03c690d1d6a17d5cbea747a25e8dbaaf784db` / `f8920cc926df83a7d04ef9d92058b3e58eeeef1d` / `ced9ec1970c8b18dee1c1a131cef5c6cf40063e5`.
- Captured worktree blob: `703d76a6a12467dc170b25586bf6235246a183a2`.
- Battery delta: L6 #include "engine/RecoveryCandidate.hpp"; L13 #include <deque>; L16 #include <mutex>; L22 #include <thread>; +15 additional hunks.
- Upstream delta: L30 AneFfnSetUp,; L116 removed: // What a model served under `engine` and `limits` (protocolLimitsFor); L120 const protocol::ProtocolLimits &limits, uint32_t lanes);; L150 removed: // width that fits and a state restore. `progress` takes the steps done of; +1 additional hunks.
- Planning disposition: Retained/disposable residency, target options and compatibility, private recovery/adoption.

## `runtime/engine/Bootstrap.mm` — S4b

- Classification: conflict.
- Tree blob IDs (base / Battery / upstream): `8c98d1cbda8ce79982eb0cc8978b7ba922897e05` / `ede1add195f33cffb802f60a6a95cedac466fb53` / `218f421392c439f133d437bf3eae4afa563f1e4b`.
- Captured worktree blob: `e3a43f3b18365163484c2fc614937692386b0416`.
- Battery delta: L6 #include <cstdlib>; L13 #include <memory>; L22 RecoveryCandidate::RecoveryCandidate() = default;; L29 bool residencyEvidenceEnabled() noexcept {; +21 additional hunks.
- Upstream delta: L66 case RuntimeBootstrapStage::AneFfnSetUp:; L121 limits.maxSimulationTokens = model::ExecutionLimits::targetVerifyRows;; L123 (model::ExecutionLimits::targetVerifyRows + 1);; L130 const protocol::ProtocolLimits &limits, uint32_t lanes) {; +16 additional hunks.
- Planning disposition: Model-less ReadyEvent needs lanes. Never transplant startup runway warmup into recovery. Preserve owner publication and stale reaping.
- Conflict stage IDs (1/2/3): `8c98d1cbda8ce79982eb0cc8978b7ba922897e05`, `218f421392c439f133d437bf3eae4afa563f1e4b`, `ede1add195f33cffb802f60a6a95cedac466fb53`.

## `runtime/engine/Cache.cpp` — S2

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `892d5522190ef0e42224f5a17e2146d48c08ed5a` / `656d8f24a4b2db4bbbd2a49ca300519ed2ef996f` / `c720a6a2a4d3ae7a3a34bf56084b499ccd4150ed`.
- Captured worktree blob: `40658ebdde6d52587e81fe037e4181078ddaed5a`.
- Battery delta: L301 const CacheProbe *probe,; L323 result.state = states_.acquireDeepest(blocks, excludedStates);; L1046 const bool heldByOffload = unit.unit == Unit::UsedState && walk.scope.statesOnly && walk.statesAreUnits &&; L1050 .stateBuffers = (now || heldByOffload) ? 1u : 0u,; +2 additional hunks.
- Upstream delta: L181 result.bytes = held.diskBytes + kv_.diskBytes();; L326 result.rendersReply = std::ranges::any_of(blocks, [&](uint64_t block) { return kv_.heldReply(block); });; L553 const uint32_t count = needed - previousSize, kept = held[static_cast<size_t>(kv::PageForm::Full)];; L1850 removed: // writes start at once: its retry releases what lands, and its blocks; +25 additional hunks.
- Planning disposition: Host ownership, retained cache and page-form/state policy union; preserve caller and fixture predicates.

## `runtime/engine/Cache.hpp` — S2

- Classification: conflict.
- Tree blob IDs (base / Battery / upstream): `1a2974a7369147b67c8729391c29d45d0badd9b4` / `0323eee7076cb795bf91e40c23316022989151c9` / `b0166a544c3a936ea9638584c3fe137f9252a0db`.
- Captured worktree blob: `89c25497e78e68ef573df683a831f1bb9e8a4037`.
- Battery delta: L52 bool stateOffloadPending = false;; L474 [[nodiscard]] std::pair<std::function<void()>, std::function<void()>>; L698 removed: // matched chain; otherwise the prompt is matched again.; L728 const CacheProbe *probe = nullptr,; +1 additional hunks.
- Upstream delta: L24 #include <string>; L52 bool rendersReply = false;; L123 model::DiskBudget::WriteRate writeRate;; L139 std::string offReason;; +13 additional hunks.
- Planning disposition: Union upstream window policy and Battery retained IO authority.
- Conflict stage IDs (1/2/3): `1a2974a7369147b67c8729391c29d45d0badd9b4`, `b0166a544c3a936ea9638584c3fe137f9252a0db`, `0323eee7076cb795bf91e40c23316022989151c9`.

## `runtime/engine/Engine.cpp` — S2

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `b9ed9f4220e60be9a0897baa26a429a157c0ab59` / `820fcadaa9a8a4d696af24348a212c711a054e1e` / `50ccdd1e92cbe860f619c2bb3bfb16d401efaf21`.
- Captured worktree blob: `1ef1fbb8765ff5413c527aec43c1a43363dd3365`.
- Battery delta: L2 #include "engine/ResourceDomainLease.hpp"; L56 struct Engine::WriterCoordinator : model::WriterRetirementPort {; L130 .limits = model.commandLimits()}, model) {; L143 if (weights_ && config_.writerLease) {; +25 additional hunks.
- Upstream delta: L31 constexpr double kBackgroundAgeMilliseconds = 10'000.0;; L166 void Engine::provideMask(uint64_t id, std::span<const uint32_t> words, std::span<const uint32_t> forced) {; L176 if (std::optional<std::string> rejected = model_.provideMask(id, words, forced)) {; L206 age(now);; +27 additional hunks.
- Planning disposition: Deferred mask record must own words AND forced tokens, replay both only for live request.

## `runtime/engine/Engine.hpp` — S2

- Classification: conflict.
- Tree blob IDs (base / Battery / upstream): `4325f75c45de7664a3279f0a1669e28c97311dc5` / `680071aa74f2eff13330b4fb486bdfaee4d13c58` / `55d7a50d04e0df66ba2f9aa950dae0a0056c7811`.
- Captured worktree blob: `e5df1b9ea1b4a533802417e0b722b3e0f1b20033`.
- Battery delta: L15 #include <atomic>; L18 #include <mutex>; L29 class ResourceDomainLease;; L81 ResourceDomainLease *writerLease = nullptr;; +14 additional hunks.
- Upstream delta: L264 void provideMask(uint64_t requestId, std::span<const uint32_t> words, std::span<const uint32_t> forced);; L293 void refreshCommandLimits() noexcept { scheduler_.setLimits(model_.commandLimits()); }; L394 removed: // leaves the last one cached when its own state fits beside it.; L493 std::optional<double> backgroundSince;; +10 additional hunks.
- Planning disposition: Host ownership, retained cache and page-form/state policy union; preserve caller and fixture predicates.
- Conflict stage IDs (1/2/3): `4325f75c45de7664a3279f0a1669e28c97311dc5`, `55d7a50d04e0df66ba2f9aa950dae0a0056c7811`, `680071aa74f2eff13330b4fb486bdfaee4d13c58`.

## `runtime/engine/FdTransport.cpp` — S3

- Classification: Battery exact / upstream unchanged.
- Tree blob IDs (base / Battery / upstream): `6af27a73ae7f82de073265213f683e7323f876d2` / `61a8b0884bcbc403e17841917b4c9122afba258f` / `6af27a73ae7f82de073265213f683e7323f876d2`.
- Captured worktree blob: `61a8b0884bcbc403e17841917b4c9122afba258f`.
- Battery delta: L366 else if (result == 0).
- Upstream delta: unchanged.
- Planning disposition: Nullable Engine/control generation, status/admission/FD and independent drain union.

## `runtime/engine/KvPageTier.hpp` — S2

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `5b11808088bdd45e3680ac6001f84cf68d891fde` / `52958f22ae23c4b6a72691ecd1776b8f35159e0d` / `169759bb20bf153ed8ffa9abb40b0bf4c0956c6e`.
- Captured worktree blob: `4a4afe74c9ca4d0aa6516a3aac5fb27b3a069c5b`.
- Battery delta: L113 [[nodiscard]] TierIo retainedIo() const noexcept override {.
- Upstream delta: L35 removed: // (kv::SlotFormat::payloadBytes). Reads go to the SSD readers beside the; L58 [[nodiscard]] uint64_t bytes() const noexcept override { return slot->bytes(); }; L86 [[nodiscard]] uint64_t slotBytes(kv::PageForm form) const override {; L97 [[nodiscard]] std::shared_ptr<KvDiskSlot> acquireSlot(kv::PageForm form,; +1 additional hunks.
- Planning disposition: Host ownership, retained cache and page-form/state policy union; preserve caller and fixture predicates.

## `runtime/engine/KvTier.hpp` — S2

- Classification: conflict.
- Tree blob IDs (base / Battery / upstream): `10a29d29127fdeb6f83cc47422f438f027e36fef` / `fc4443324ebdf7f2b86a8130ed7a34ee8a34ceb8` / `6a502813eb4ecd7b2af77ee8cfe3343ea739e0ed`.
- Captured worktree blob: `3395e7ef45d6d6aed6dadf65526651784d7fd366`.
- Battery delta: L57 struct TierIo final {.
- Upstream delta: L3 #include "model/Model.hpp"; L11 removed: namespace splash::model {; L21 [[nodiscard]] virtual uint64_t bytes() const noexcept = 0;; L54 [[nodiscard]] virtual uint64_t slotBytes(kv::PageForm form) const = 0;; +2 additional hunks.
- Planning disposition: Union slotBytes(PageForm) and retainedIo witness, including implementation and fakes.
- Conflict stage IDs (1/2/3): `10a29d29127fdeb6f83cc47422f438f027e36fef`, `6a502813eb4ecd7b2af77ee8cfe3343ea739e0ed`, `fc4443324ebdf7f2b86a8130ed7a34ee8a34ceb8`.

## `runtime/engine/MemoryGovernor.cpp` — S2

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `bf1516570b593006ccbcba83d0e480903431428d` / `ff8924fdd18222cd743b0e3dc9c1aa8cca1d4553` / `aa2842b847750e0686799cd32f3aa049a6695ae5`.
- Captured worktree blob: `5142723f6018123f4f3edc651a7672c4baac4095`.
- Battery delta: L6 #include "engine/ResourceDomainLease.hpp"; L145 MemoryGovernor::~MemoryGovernor() {; L163 ledger_.bindAuthoritySlot(&authority_);; L184 publishSnapshot();; +15 additional hunks.
- Upstream delta: L442 FreeResult MemoryGovernor::hostPass(uint64_t target, bool forRefusedStart) {; L503 pass = hostPass(kHostMarginBytes + refused, refused != 0);; L506 pass = hostPass(std::min(kHostMarginBytes, deficit), refused != 0);.
- Planning disposition: Host ownership, retained cache and page-form/state policy union; preserve caller and fixture predicates.

## `runtime/engine/MemoryGovernor.hpp` — S2

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `9c7da729d54a2af551272f28ccabcc41919873a0` / `6853308d1c8867fb986547ebcf4b40315621982c` / `87d63ef0c91bcce02c6c5eeef1026764f31bbeea`.
- Captured worktree blob: `79d1674898fbe0c9dd98ba7c7f441ce0823e0bbe`.
- Battery delta: L9 #include <memory>; L22 class ResourceDomainAuthority;; L169 removed: // pass all run on the native loop thread; nothing here is synchronized.; L195 ~MemoryGovernor();; +8 additional hunks.
- Upstream delta: L344 [[nodiscard]] FreeResult hostPass(uint64_t target, bool forRefusedStart);.
- Planning disposition: Host ownership, retained cache and page-form/state policy union; preserve caller and fixture predicates.

## `runtime/engine/MemoryLedger.cpp` — S2

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `e915a69044d7f21bb1fc85153d20a82d31cd324f` / `e51f6fbc2abd71d4fecb63d6945b9e183f58aceb` / `eca5e612b4f3b6857833d0125b36bf3400c3b8d4`.
- Captured worktree blob: `1b7a34c32536d4afacabff30f11ac028f506dd77`.
- Battery delta: L5 #include "engine/ResourceDomainLease.hpp"; L165 uint64_t generation = 0;; L175 MemoryLedger::MutationGuard::MutationGuard(const MemoryLedger &ledger, bool failStop) {; L191 MutationGuard guard(*this);; +33 additional hunks.
- Upstream delta: L108 .certainReuse = spec.cls == ClaimClass::Growth || (host && !critical && !spec.forRefusedStart) ? Reuse::None.
- Planning disposition: Host ownership, retained cache and page-form/state policy union; preserve caller and fixture predicates.

## `runtime/engine/MemoryLedger.hpp` — S2

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `da35fb989524bbe8353c046232ef2a90c99760bd` / `ad905d8812e86784e85d652483753b80905ed41d` / `081f38fbb13ca1fa7b5edcfbe1f0f7b4b6ec395a`.
- Captured worktree blob: `ea1ab776cc3ed51d2d626be07888d064c101d8a7`.
- Battery delta: L18 #include <utility>; L21 class ResourceDomainAuthority;; L425 removed: // Registration (startup; stable for the process). An account's current; L437 class ModelRegistration final {; +3 additional hunks.
- Upstream delta: L109 bool forRefusedStart = false;; L246 removed: // Certain reuse, which a request rebuilds at its whole prefill, goes to.
- Planning disposition: Host ownership, retained cache and page-form/state policy union; preserve caller and fixture predicates.

## `runtime/engine/ModelResidency.hpp` — S4b

- Classification: Battery exact / upstream unchanged.
- Tree blob IDs (base / Battery / upstream): `-` / `374184550ec9cfce44cad2df122475fc52fc7676` / `-`.
- Captured worktree blob: `374184550ec9cfce44cad2df122475fc52fc7676`.
- Battery delta: new file.
- Upstream delta: no captured bytes.
- Planning disposition: Retained/disposable residency, target options and compatibility, private recovery/adoption.

## `runtime/engine/NativeArguments.cpp` — S4b

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `f55c54b1947cb81bbcc9dc7c0e7155ec8690f044` / `275b208ad8b717216553679e74211195653bdf56` / `e9ef4ff9561ca146fe9f8d0031c9dc8665efaa31`.
- Captured worktree blob: `a1125521431be23e3d6a07e957ffb95fb4590cf6`.
- Battery delta: L130 for (; next < argc;) {; L132 if (option == "--pause-on-battery") {; L202 next += 2;.
- Upstream delta: L142 } else if (option == "--cached-states") {; L188 } else if (option == "--ane-calibration") {; L200 } else if (option == "--max-concurrent-requests") {.
- Planning disposition: Retained/disposable residency, target options and compatibility, private recovery/adoption.

## `runtime/engine/NativeArguments.hpp` — S4b

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `f76cf9bab7baa8cb9fc3dc6b0da76561e3286ab4` / `5c6aefc5ad472112ac4ba081cc0dbbf9c700ed0c` / `4fe1970b54765931d910ae158bb7db1cfb329d2f`.
- Captured worktree blob: `16e0c0af9bc58e2733869766e9d28cbf30cf521d`.
- Battery delta: L95 bool pauseOnBattery = false;.
- Upstream delta: L57 bool exactCachedStates = false;; L72 bool recalibrateAne = false;; L98 uint32_t lanes = model::ExecutionLimits::defaultLanes;.
- Planning disposition: Retained/disposable residency, target options and compatibility, private recovery/adoption.

## `runtime/engine/NativeRuntime.cpp` — S3

- Classification: conflict.
- Tree blob IDs (base / Battery / upstream): `c99c7975cbd88f8895f01cf26e742d825f56b556` / `82bf0b71dfbd8870c9f47946a23a70d308c84767` / `3c14927dff7002017f0c847766d8e44a39f12c13`.
- Captured worktree blob: `1b60531c9ada358ff6a6bb628b647582809efd56`.
- Battery delta: L10 #include <memory>; L24 NativeRuntime::NativeRuntime(NativeLoopConfig config, double idleReleaseSeconds,; L29 : config_(std::move(config)), idleReleaseSeconds_(idleReleaseSeconds),; L44 evidence_->loop = this;; +25 additional hunks.
- Upstream delta: L225 engineRequest.headTokens = request.headTokens;; L281 core_.provideMask(mask.requestId, mask.maskWords, mask.forcedTokens);; L401 void NativeRuntime::started(uint64_t requestId, const engine::StartFound &found,; L405 send(protocol::StartEvent{requestId, lane, found.matchedPromptTokens, found.prefixTokens,; +4 additional hunks.
- Planning disposition: Nullable Engine/control generation, status/admission/FD and independent drain union.
- Conflict stage IDs (1/2/3): `c99c7975cbd88f8895f01cf26e742d825f56b556`, `3c14927dff7002017f0c847766d8e44a39f12c13`, `82bf0b71dfbd8870c9f47946a23a70d308c84767`.

## `runtime/engine/NativeRuntime.hpp` — S3

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `7a9553a88e79bfc565f2bc131c59d20fef0099fc` / `5cfdc8b64ba2a0d20f1c34f9e62087ce3be988cd` / `2049862549f3f205029f7fab5f347be9e3b413f2`.
- Captured worktree blob: `f6a6784c44c0aa03649371fe49dc3985eca43498`.
- Battery delta: L7 #include "engine/PowerSource.hpp"; L15 #include <memory>; L25 removed: // The loop's constructor refuses a config without the engine's weights; L59 struct NativeAdmissionGate final {; +19 additional hunks.
- Upstream delta: L96 void refreshCommandLimits() noexcept { core_.refreshCommandLimits(); }; L161 void started(uint64_t requestId, const engine::StartFound &found,; L170 void maskRequested(const ModelMaskRequest &request) override;.
- Planning disposition: Replace obsolete core_.refreshCommandLimits value access; private candidate Engine refresh is direct.

## `runtime/engine/PowerSource.hpp` — S3

- Classification: Battery exact / upstream unchanged.
- Tree blob IDs (base / Battery / upstream): `-` / `bd23e6116ae4d237539c5764f417cecd99c55631` / `-`.
- Captured worktree blob: `bd23e6116ae4d237539c5764f417cecd99c55631`.
- Battery delta: new file.
- Upstream delta: no captured bytes.
- Planning disposition: Nullable Engine/control generation, status/admission/FD and independent drain union.

## `runtime/engine/PowerSource.mm` — S3

- Classification: Battery exact / upstream unchanged.
- Tree blob IDs (base / Battery / upstream): `-` / `cf6addee76f0980ab9affa5131dc84570dd101c1` / `-`.
- Captured worktree blob: `cf6addee76f0980ab9affa5131dc84570dd101c1`.
- Battery delta: new file.
- Upstream delta: no captured bytes.
- Planning disposition: Nullable Engine/control generation, status/admission/FD and independent drain union.

## `runtime/engine/Protocol.cpp` — S1

- Classification: conflict.
- Tree blob IDs (base / Battery / upstream): `7696335f8b768568a943a8bd07bee71ef5513be2` / `08095ec935fbe70cc9016ad7d02f4cd5e1babef6` / `a91111f9f35b31a3161f5e40d66417166ee591c7`.
- Captured worktree blob: `1047ab74e4be21941a63ddaa62ce39e56b61d09d`.
- Battery delta: L33 constexpr uint64_t kStartFixedBytes = 20;; L447 if (!event.capacityTokens || event.matchedPromptTokens > event.capacityTokens); L643 writer.u32(event.capacityTokens);.
- Upstream delta: L29 constexpr uint64_t kMaskResponseFixedBytes = 24;; L33 constexpr uint64_t kStartFixedBytes = 22;; L43 uint64_t forcedWords(const ProtocolLimits &limits) {; L93 if (!checkedMultiply(limits.maxMaskWords + forcedWords(limits), sizeof(uint32_t), variable) ||; +17 additional hunks.
- Planning disposition: 26-byte candidate payload plus enum/bool/capacity validation; preserve all frame types.
- Conflict stage IDs (1/2/3): `7696335f8b768568a943a8bd07bee71ef5513be2`, `a91111f9f35b31a3161f5e40d66417166ee591c7`, `08095ec935fbe70cc9016ad7d02f4cd5e1babef6`.

## `runtime/engine/Protocol.hpp` — S1

- Classification: conflict.
- Tree blob IDs (base / Battery / upstream): `b5db05ce6074f3da73d8136318c82aca94c44645` / `9d4b9b164ec628203636ec086770e70557596fdc` / `2a2afbd2912be61ddf0c261307001efc7fbe44e6`.
- Captured worktree blob: `19c9c8004a511595d6b2c8707b04fadfbbdcab2b`.
- Battery delta: L21 inline constexpr uint16_t kProtocolVersion = 14;; L272 removed: // The context this start serves: the one asked for, or what its plan holds;; L289 StartEvent(uint64_t request, uint32_t laneValue, uint32_t matched, uint32_t capacity); L296 uint32_t matchedPromptTokens;.
- Upstream delta: L21 inline constexpr uint16_t kProtocolVersion = 16;; L118 uint32_t imagePatchPixels = ops::kImagePatchPixels; // the side of a grid's patch (ImageSpan); L147 inline constexpr uint64_t kRequestFixedBytes = 118;; L165 removed: // Sorted, non-overlapping image spans and their resized uint8 RGB pixels,; +10 additional hunks.
- Planning disposition: Candidate coordinated v17 and StartEvent union; preserve limits and forced masks.
- Conflict stage IDs (1/2/3): `b5db05ce6074f3da73d8136318c82aca94c44645`, `2a2afbd2912be61ddf0c261307001efc7fbe44e6`, `9d4b9b164ec628203636ec086770e70557596fdc`.

## `runtime/engine/RecoveryCandidate.hpp` — S4b

- Classification: Battery exact / upstream unchanged.
- Tree blob IDs (base / Battery / upstream): `-` / `284d80713a72c2ba419ba56edf00aade1b132c7e` / `-`.
- Captured worktree blob: `284d80713a72c2ba419ba56edf00aade1b132c7e`.
- Battery delta: new file.
- Upstream delta: no captured bytes.
- Planning disposition: Retained/disposable residency, target options and compatibility, private recovery/adoption.

## `runtime/engine/ReleasableMemory.hpp` — S4b

- Classification: Battery exact / upstream unchanged.
- Tree blob IDs (base / Battery / upstream): `2fc26e794088004ad6c5e33b2a7c21169d4949a6` / `dde0218158fe0c0342419cb84e848af90ba9662f` / `2fc26e794088004ad6c5e33b2a7c21169d4949a6`.
- Captured worktree blob: `dde0218158fe0c0342419cb84e848af90ba9662f`.
- Battery delta: L67 [[nodiscard]] bool writerIntervalActive() const noexcept override {; L108 void completionRecipients(std::vector<model::WeightMemory *> &out) override {.
- Upstream delta: unchanged.
- Planning disposition: Retained/disposable residency, target options and compatibility, private recovery/adoption.

## `runtime/engine/ResourceDomainLease.cpp` — S2

- Classification: Battery exact / upstream unchanged.
- Tree blob IDs (base / Battery / upstream): `-` / `7ca2691f90b23a333b287ae7cd6d26e4f24c9b34` / `-`.
- Captured worktree blob: `7ca2691f90b23a333b287ae7cd6d26e4f24c9b34`.
- Battery delta: new file.
- Upstream delta: no captured bytes.
- Planning disposition: Host ownership, retained cache and page-form/state policy union; preserve caller and fixture predicates.

## `runtime/engine/ResourceDomainLease.hpp` — S2

- Classification: Battery exact / upstream unchanged.
- Tree blob IDs (base / Battery / upstream): `-` / `5f2ac6a5e55edb2b2ea1bf77e39565c4086cd704` / `-`.
- Captured worktree blob: `5f2ac6a5e55edb2b2ea1bf77e39565c4086cd704`.
- Battery delta: new file.
- Upstream delta: no captured bytes.
- Planning disposition: Host ownership, retained cache and page-form/state policy union; preserve caller and fixture predicates.

## `runtime/engine/RuntimeResources.hpp` — S3

- Classification: conflict.
- Tree blob IDs (base / Battery / upstream): `92c725fb57698ee8988af3be8cf873165bcb7c33` / `19992472c71f9d96cd8ccae010eedc93855147c7` / `641b216f9f9672c360178c55be296a76a59b7c09`.
- Captured worktree blob: `eaae726f7132751d35daa8d4520546dc770de22b`.
- Battery delta: L6 #include "engine/ModelResidency.hpp"; L8 #include "engine/WriteBehind.hpp"; L13 #include "engine/ResourceDomainLease.hpp"; L43 struct EngineConfig;; +17 additional hunks.
- Upstream delta: L107 bool exactCachedStates = false;; L163 removed: // --verify-rows: the rows of the draft's block a decode cycle verifies; L170 uint32_t lanes = model::ExecutionLimits::defaultLanes;; L305 removed: // each state copy's label takes its state's current recency, both files; +8 additional hunks.
- Planning disposition: Shared header must be resolved before Status and NativeArguments compile. Preserve target lanes, cached-state and late-ANE interfaces.
- Conflict stage IDs (1/2/3): `92c725fb57698ee8988af3be8cf873165bcb7c33`, `641b216f9f9672c360178c55be296a76a59b7c09`, `19992472c71f9d96cd8ccae010eedc93855147c7`.

## `runtime/engine/RuntimeResources.mm` — S4b

- Classification: conflict.
- Tree blob IDs (base / Battery / upstream): `fda609ea28fc2af13180955e9db3208814b534ac` / `ccfaf73a83d06c2e716b336494111963593d6e9d` / `a3f32cbd1295501fc91eeee0ff3032df85b5f34c`.
- Captured worktree blob: `f0680f33bdb8674cc22f0f9f417044d7303f714d`.
- Battery delta: L28 #include <type_traits>; L182 removed: // The split's part of what the engine gives back while idle, if it runs one.; L606 static_assert(std::is_nothrow_move_constructible_v<model::LoadedModel>);; L677 PersistentCacheFiles &&persistentCache,; +36 additional hunks.
- Upstream delta: L182 removed: // The split's part of what the engine gives back while idle, if it runs one.; L193 std::string offReason;; L252 removed: std::optional<std::string> off;; L248 tier.offReason = "for its root, " + *rootRefusal + "; for temporary files, " + *temporaryRefusal;; +59 additional hunks.
- Planning disposition: Move late split/pending/outcome and dynamic ReleasableMemory callbacks into heap-stable residency Storage; preserve graph identity.
- Conflict stage IDs (1/2/3): `fda609ea28fc2af13180955e9db3208814b534ac`, `a3f32cbd1295501fc91eeee0ff3032df85b5f34c`, `ccfaf73a83d06c2e716b336494111963593d6e9d`.

## `runtime/engine/StateCache.cpp` — S2

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `7cb6ad2385df58a540d729f945dd53711964c40d` / `557d34f48ee5d802efc19729edebb0a99fcca79f` / `6440aeb80adb8dec71851ef97d92617619f66a18`.
- Captured worktree blob: `0e7f9aaa057f4965ee7a8866e2c38cde1e78d7d9`.
- Battery delta: L70 StateCache::acquireDeepest(std::span<const uint64_t> kvChain,; L75 if (std::ranges::find(excluded, *block) != excluded.end()); L85 if (found == entries_.end() || found->second.invalid || writing(kvBlock)).
- Upstream delta: L230 void StateCache::markReply(StateCheckpoint checkpoint) noexcept {; L262 entry.reply = Reply::None;; L415 return found != entries_.end() && writer(found->second) && found->second.ram->canOffload(inUse(kvBlock));; L440 writers -= result.writes && writer(found->second) ? 1 : 0;; +3 additional hunks.
- Planning disposition: Preserve reply promotion/reclaim policy and pending/failed offload exclusion.

## `runtime/engine/StateCache.hpp` — S2

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `7a76855290016d2fd8755d71b7e75ad90b1a6c44` / `a7fa2fa8a615341258a6f6401271bbad15c1846d` / `758af7ca3fea0e03170a22f36b5f7b298a10bfc3`.
- Captured worktree blob: `97c0eaac76ccfc670164fd3fd50abc144cb09698`.
- Battery delta: L9 #include <algorithm>; L157 [[nodiscard]] std::function<void()> installCompletion(std::function<void()> &&slot) noexcept {; L174 acquireDeepest(std::span<const uint64_t> kvChain,; L346 [[nodiscard]] bool offloadLanded() const noexcept {.
- Upstream delta: L186 void markReply(StateCheckpoint checkpoint) noexcept;; L250 removed: // A reclaim of the state at this block writes it: it has no disk copy and; L334 enum class Reply : uint8_t { None, Opportunistic, Kept };; L341 Reply reply = Reply::None;; +2 additional hunks.
- Planning disposition: Host ownership, retained cache and page-form/state policy union; preserve caller and fixture predicates.

## `runtime/engine/Status.cpp` — S3

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `58689e554e983f3b6b3a1f0faed43f7d4d35f140` / `1792bc95d6d9e43e0ea2e85602c1989fab9704ea` / `eb8c15246d745bb6e5306ea867498d553a51ad3b`.
- Captured worktree blob: `ab6ab6494a531e303b2cd43e6c0cc7bee001ae3e`.
- Battery delta: L72 const char *boolean(bool value) { return value ? "true" : "false"; }; L720 if (sample.lifecycle && !validLifecycleStatus(*sample.lifecycle)); L738 const bool ready = (!sample.lifecycle || sample.lifecycle->inferenceReady) && sample.metalHealthy && hostSafe &&; L748 if (sample.lifecycle) {; +1 additional hunks.
- Upstream delta: L107 removed: // (model::SparseRowUse, and ops::MoePhase for model::ExpertStoreStats::uses).; L485 .field("idle_cached_cells", telemetry.idleCachedCells); L507 void writeDisk(json::Writer &w, const engine::EngineSnapshot &core, const StatusSample &sample) {; L510 const std::optional<StatusSample::KvSpill> &spill = sample.kvSpill;; +11 additional hunks.
- Planning disposition: Union target cache telemetry and Battery model-less optional metrics/revision validation.

## `runtime/engine/Status.hpp` — S3

- Classification: Battery exact / upstream unchanged.
- Tree blob IDs (base / Battery / upstream): `8d31e14a71656a00154d8c255775a2c4a502794d` / `961fd84755ea857f8ad8eeb173997e56275144a2` / `8d31e14a71656a00154d8c255775a2c4a502794d`.
- Captured worktree blob: `961fd84755ea857f8ad8eeb173997e56275144a2`.
- Battery delta: L24 struct NativeLoopTiming { double maxTickMilliseconds = 0.0; };; L191 std::optional<LifecycleStatusSnapshot> lifecycle;; L204 [[nodiscard]] std::string runtimeStatusJson(const ResourceSnapshot &resources,.
- Upstream delta: unchanged.
- Planning disposition: Nullable Engine/control generation, status/admission/FD and independent drain union.

## `runtime/engine/WeightResidency.cpp` — S2

- Classification: Battery exact / upstream unchanged.
- Tree blob IDs (base / Battery / upstream): `11fde17dfe21c7753998123eba15c8e91c5f0e55` / `5ab704408458d981ad43ab0339156cdadf3c8de0` / `11fde17dfe21c7753998123eba15c8e91c5f0e55`.
- Captured worktree blob: `5ab704408458d981ad43ab0339156cdadf3c8de0`.
- Battery delta: L29 return refuse(now, refusal);; L43 WeightResidency::Step WeightResidency::refuse(double now, const metal::MetalAllocationError &refusal) {.
- Upstream delta: unchanged.
- Planning disposition: Host ownership, retained cache and page-form/state policy union; preserve caller and fixture predicates.

## `runtime/engine/WeightResidency.hpp` — S2

- Classification: Battery exact / upstream unchanged.
- Tree blob IDs (base / Battery / upstream): `b2ca521de42a9e559f3296f88c26f120544d1bcc` / `c07d5007fec7f2ea75a4a90115bd620588228322` / `b2ca521de42a9e559f3296f88c26f120544d1bcc`.
- Captured worktree blob: `c07d5007fec7f2ea75a4a90115bd620588228322`.
- Battery delta: L57 [[nodiscard]] bool writerIntervalActive() const noexcept { return config_.weights->writerIntervalActive(); }; L69 void completionRecipients(std::vector<model::WeightMemory *> &out) { config_.weights->completionRecipients(out); }; L84 Step refuse(double now, const metal::MetalAllocationError &refusal);.
- Upstream delta: unchanged.
- Planning disposition: Host ownership, retained cache and page-form/state policy union; preserve caller and fixture predicates.

## `runtime/main.mm` — S4b

- Classification: conflict.
- Tree blob IDs (base / Battery / upstream): `bea6c73504cb1e864ae2598514cba762eec3dc75` / `1d01e1972c70709a61cd45bcf19b3a96de94183b` / `665ccd17dbec9b3dd17dbca6402c129bc2315001`.
- Captured worktree blob: `2454af02fcf6b9b3106fa5f706081ec587dba689`.
- Battery delta: L9 #include "engine/PowerSource.hpp"; L28 #include <functional>; L40 #ifdef SPLASH_INTEGRATION_TEST_POWER; L164 " [--kv-spill always] [--kv-window-trim on|off] [--verify-rows auto|all]"; +21 additional hunks.
- Upstream delta: L151 " [--kv-format int8|bf16] [--state-format fp32|bf16] [--cached-states int8|exact] [--decode-share SHARE]"; L157 " [--kv-spill always] [--kv-window-trim on|off] [--verify-rows auto|all]"; L161 writeStderrLine("       " + command + " vision-check mlx-affine|gguf safetensors|gguf CONFIG ROOT");; L232 config.resources.exactCachedStates = arguments.exactCachedStates;; +4 additional hunks.
- Planning disposition: Preserve target help/lanes and default-off power observer, callback registration before sample, teardown ordering.
- Conflict stage IDs (1/2/3): `bea6c73504cb1e864ae2598514cba762eec3dc75`, `665ccd17dbec9b3dd17dbca6402c129bc2315001`, `1d01e1972c70709a61cd45bcf19b3a96de94183b`.

## `runtime/metal/MetalBackend.hpp` — S4a

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `3e88827f42abf6efc89b10ffd938b64863e491c4` / `13dd7e669ec35c6b6b0f2cbb2c54a867072b79e5` / `89a36a2ce984996b9795526ec9685a08741f7e2e`.
- Captured worktree blob: `31b1f7695b1d82941588c89cc393252c1d057413`.
- Battery delta: L4 #include "ResourceAuthority.hpp"; L22 namespace splash::engine { class ResourceDomainAuthority; }; L340 struct CallbackRetirement final {; L411 class MetalBackend final : public AuthorityBinding {; +3 additional hunks.
- Upstream delta: L293 double encodeGpuSeconds = 0.0;; L509 [[nodiscard]] CommandTicket.
- Planning disposition: Target execution/serialization formats and Battery ownership, integrity and retirement.

## `runtime/metal/MetalBackend.mm` — S4a

- Classification: conflict.
- Tree blob IDs (base / Battery / upstream): `a8543228752032a43066613f53efa3c39bbf45b5` / `a5e081ac84c226d572b40ceddd9055e89090ad53` / `1fce749e84e33c60ae3098523881f9a167b71ce7`.
- Captured worktree blob: `c200643930eb766b8bb955961b3944eb2951d012`.
- Battery delta: L467 class CallbackSeat final {; L522 std::atomic<uint32_t> gpuCallbacksOwed{0};; L720 CallbackSeat workSeat, thenSeat, timingSeat;; L784 for (Step &step : steps) {; +21 additional hunks.
- Upstream delta: L209 NSUInteger checkEvents(std::span<const EventStep> events, size_t dispatches, NSUInteger earlier = 0) {; L211 NSUInteger buffers = earlier + 1;; L333 removed: // The pipeline of function `name` of `source` at these function constants.; L340 std::string_view name, std::span<const uint32_t> constants,; +31 additional hunks.
- Planning disposition: Target beginSubmission() and aggregate commitSubmission; second-part build failure clears completion, so arm callback seat after final completion selection. Catch-path proof remains open.
- Conflict stage IDs (1/2/3): `a8543228752032a43066613f53efa3c39bbf45b5`, `1fce749e84e33c60ae3098523881f9a167b71ce7`, `a5e081ac84c226d572b40ceddd9055e89090ad53`.

## `runtime/model/Model.hpp` — S2

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `be94aa2120535221a0046fa4e1a4bdbabfcb3d51` / `7a3d5246e712bc74fde297be69b1610bb1b0ce89` / `058763f0880f5fa71cf247612bb24af5b58c04f5`.
- Captured worktree blob: `598ac109ae6fd03eca0f0ea963a920d3c9f744d3`.
- Battery delta: L800 struct Descendants final {.
- Upstream delta: L4 #include "ops/LaneRows.hpp"; L29 namespace metal {; L164 removed: // the image's resized pixels, and a 128-bit digest of that content.; L184 uint32_t contentHeight = 0;; +33 additional hunks.
- Planning disposition: Host ownership, retained cache and page-form/state policy union; preserve caller and fixture predicates.

## `runtime/model/QwenState.cpp` — S4a

- Classification: conflict.
- Tree blob IDs (base / Battery / upstream): `f85fc943759ba9466370a6754137a1e8c514d8ba` / `749b33b006378ea3a4d876a05c719eb28b2c5420` / `4d645d70e8b7a39913c73aad925edaf4473ceef7`.
- Captured worktree blob: `d1e2f04b19511bd34e0c1cd59afe92886ca6534c`.
- Battery delta: L3 #include <CommonCrypto/CommonDigest.h>; L6 #include <cstdlib>; L9 #include <mutex>; L56 using PayloadDigest = std::array<uint8_t, CC_SHA256_DIGEST_LENGTH>;; +17 additional hunks.
- Upstream delta: L3 #include "metal/CommandGraph.hpp"; L46 std::vector<std::span<std::byte>> stateSpans(const MetalBuffer &cell, uint64_t cellBytes, const MetalBuffer &window) {; L48 if (cellBytes); L58 void copyBesideRecurrent(const MetalBuffer &to, uint64_t toRecurrentBytes, const MetalBuffer &from,; +51 additional hunks.
- Planning disposition: Hash target serialized cached bytes + window before decode, lengths, committed and promotion; preserve source on destination-local failure.
- Conflict stage IDs (1/2/3): `f85fc943759ba9466370a6754137a1e8c514d8ba`, `4d645d70e8b7a39913c73aad925edaf4473ceef7`, `749b33b006378ea3a4d876a05c719eb28b2c5420`.

## `runtime/model/QwenState.hpp` — S4a

- Classification: conflict.
- Tree blob IDs (base / Battery / upstream): `93989f000f5512b9be2edf55bdf4e2d94c9f4aa1` / `cd52f7bd5096554cd0ad6022930b327ba25e6f84` / `a08872d24714da22b4a81b4df7fb2a924b87c9ca`.
- Captured worktree blob: `1891034544a120440edba931169c25d36b5b9a48`.
- Battery delta: L195 std::shared_ptr<SlotFile::Slot> disk,; L215 std::array<uint8_t, 32> payloadSha256_{};.
- Upstream delta: L3 #include "metal/CommandGraph.hpp"; L37 [[nodiscard]] uint64_t groupCellBytes(const GdnStateLayout &layout) noexcept;; L48 enum class GdnCellKind : uint8_t { Running, Cached };; L66 GdnStateLayout layout, GdnCellKind kind,; +31 additional hunks.
- Planning disposition: Union cached/running cell geometry and digest ownership; align constructors.
- Conflict stage IDs (1/2/3): `93989f000f5512b9be2edf55bdf4e2d94c9f4aa1`, `a08872d24714da22b4a81b4df7fb2a924b87c9ca`, `cd52f7bd5096554cd0ad6022930b327ba25e6f84`.

## `runtime/model/Runtime.cpp` — S4a

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `802e626fc5a9379c6c7b10b83fbe3e0263795b59` / `cbb62d8535ecf144549d84934a6f1b2b500af12b` / `038f110ed517dd9f15d08d73f7436dffca870701`.
- Captured worktree blob: `206d288b3955490f3782f1fb0abd6d2cc90a7f28`.
- Battery delta: L2754 Model::Descendants Runtime::descendants() const noexcept {.
- Upstream delta: L7 #include "Checked.hpp"; L12 #include "model/LookupProposals.hpp"; L18 #include "model/StepCosts.hpp"; L34 #include <bit>; +260 additional hunks.
- Planning disposition: Target execution/serialization formats and Battery ownership, integrity and retirement.

## `runtime/model/Runtime.hpp` — S4a

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `793467f5a84ab29a1e3e14efe4285bf3c2a14422` / `4e2791c2c652a3d4e8d07d66411da6a13187b3e4` / `1db4135eb3b593d23ee0104a690449ed0741e31c`.
- Captured worktree blob: `3a6220a9b951876a73fb4bb94ef5fe44c48c52c8`.
- Battery delta: L28 [[nodiscard]] Descendants descendants() const noexcept override;.
- Upstream delta: L4 #include "model/VerifyBudget.hpp"; L54 [[nodiscard]] bool capturesInDecode() const noexcept override;; L66 provideMask(uint64_t requestId, std::span<const uint32_t> words, std::span<const uint32_t> forced) override;; L69 [[nodiscard]] std::vector<uint32_t> prefillRowClasses() const override;; +2 additional hunks.
- Planning disposition: Target execution/serialization formats and Battery ownership, integrity and retirement.

## `runtime/model/WeightImages.cpp` — S4a

- Classification: conflict.
- Tree blob IDs (base / Battery / upstream): `61e9c05094556a62000abd910272468fcc78a872` / `362990ca0909ffb8f63f601b5c3a42cf1775ca6b` / `7d9f4205de8c6ed833819eeb910c6db269339b6e`.
- Captured worktree blob: `6dadc385962daf8f909d72f90adfabb8d3f6bad0`.
- Battery delta: L29 WeightImages::~WeightImages() {; L97 if (writerIntervalActive()) throw std::logic_error("release while external writer is active");; L109 return writerIntervalActive() || (writing_ && !writing_->ended.load(std::memory_order_acquire));; L126 auto writing = std::make_unique<Writing>();; +1 additional hunks.
- Upstream delta: L21 if (released_ && restored_) throw std::logic_error("weights load while a restore is under way");; L27 image.declaredBytes ? image.declaredBytes : buffer.sizeBytes(), contentIdentity_,; L76 removed: // released weights..
- Planning disposition: Preserve planned-image representation plus external writer interval, rollback and retirement.
- Conflict stage IDs (1/2/3): `61e9c05094556a62000abd910272468fcc78a872`, `7d9f4205de8c6ed833819eeb910c6db269339b6e`, `362990ca0909ffb8f63f601b5c3a42cf1775ca6b`.

## `runtime/model/WeightImages.hpp` — S4a

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `e0703d152121487b7df66f1cbe82846bdd14f507` / `a9cfe4fc684f293f818b23911b65a0cee3c38ea4` / `8b2d59538dd581089277ab783952e8affc1b2c6f`.
- Captured worktree blob: `bbce31cbf38649e1b259e0156b10670b6769d727`.
- Battery delta: L85 void enableExternalWriter() override;; L97 void completionRecipients(std::vector<WeightMemory *> &out) override { out.push_back(this); }; L135 bool externalWriter_ = false;.
- Upstream delta: L38 removed: // its writer, and the size its record declares when not that one; L51 std::shared_ptr<const std::vector<gguf::Fill>> planned = {};; L74 removed: // Allocates the image's buffer, writes it and returns its file..
- Planning disposition: Target execution/serialization formats and Battery ownership, integrity and retirement.

## `runtime/model/WeightMemory.hpp` — S2

- Classification: Battery exact / upstream unchanged.
- Tree blob IDs (base / Battery / upstream): `d765411e42ca885def049fc5274160f28f00193f` / `7ca8f8e2b8eb2cb5f13e45e5b84b3c4aebfbd98e` / `d765411e42ca885def049fc5274160f28f00193f`.
- Captured worktree blob: `7ca8f8e2b8eb2cb5f13e45e5b84b3c4aebfbd98e`.
- Battery delta: L5 #include <exception>; L7 #include <stdexcept>; L13 class WriterRetirementPort {; L57 [[nodiscard]] virtual bool writerIntervalActive() const noexcept { return false; }; +1 additional hunks.
- Upstream delta: unchanged.
- Planning disposition: Host ownership, retained cache and page-form/state policy union; preserve caller and fixture predicates.

## `runtime/ops/AneFfn.hpp` — S4a

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `f82220c67c62d02d8ca8adfc0b7ab8f567e42e5a` / `3bf799885011064521c540c8fc08f3406144c5dd` / `206caf66aaf42f883e55d0c5492f7892c89687f9`.
- Captured worktree blob: `d6a1301f1dc4c659f3ce7750a31ecfd2928dd24c`.
- Battery delta: L129 [[nodiscard]] uint32_t agentJobs() const noexcept { return handoff_.outstanding(); }.
- Upstream delta: L25 removed: // The dense FFN of a prefill chunk split by intermediate channel between the; L28 removed: // the ANE runs the rest as one W8A8 program over the chunk's rows, with int8; L31 removed: // to its own. A shared event orders each layer's ANE evaluation between the; L40 removed: // A chunk runs on the smallest of the program's functions that holds it,; +30 additional hunks.
- Planning disposition: Target execution/serialization formats and Battery ownership, integrity and retirement.

## `server/backend.py` — S5

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `88900ea5e9f6d5acb024bae595c0322d34cdf676` / `a9b5016d64324a4ff7be925ff8bb1e00bcd2b098` / `951330e05087a8f6f0c6555acc6dfb37781a14cc`.
- Captured worktree blob: `581d0f6ec960f9981ee800e3be1131bbc5e6600b`.
- Battery delta: L5 import json; L7 import os; L11 import weakref; L35 STATUS_LIFECYCLE_FRESHNESS_SECONDS = 0.25; +20 additional hunks.
- Upstream delta: L17 from .chat_format import ChatFormat; L56 f"the thinking end {text!r} must end with {chat_format.think_close} "; L67 # A start's state source as usage names it: null for none.; L83 # What its start found beside the cached prefix (wire.StartEvent): how; +24 additional hunks.
- Planning disposition: Consumes capacity_tokens plus prefix_tokens/state_source/lost_state; preserve ordering and static ceiling.

## `server/dialects/scoring.py` — S5

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `a1803a8d00578834689e1307c53aa98b96d6a1c6` / `4fa239e04c4adf943973f47c08bcba8a593097c0` / `ce9cb5ac320f7e7b6c846093a8e85f03b05b6892`.
- Captured worktree blob: `a321a1f7d4726bbbaf1bdd6203eb1f2ec192aee5`.
- Battery delta: L644 context = app._serving_context(); L708 context = app._serving_context().
- Upstream delta: L44 removed: from ..chat_format import THINK_END, THINK_START; L54 from ..tokenization import tokenizable, unquoted; L197 that opens its reasoning itself (chat_format.think_start_ids), which; L215 The messages hold what the request sent, so the template renders them; +4 additional hunks.
- Planning disposition: Public serving/Swift/CLI union with effective capacity, passive readiness and exact fixture assertions.

## `server/frontend.py` — S5

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `9bd07b775048223ed676f587c427dc265e5a81a8` / `16cf96feed160a56de3f37d31f36bb389dcdd902` / `01aac5d2a591f94320cb2ab554f152fd399d54d3`.
- Captured worktree blob: `cc5f8e8a4b04db7c826ec4328c4fe4d1abafaa67`.
- Battery delta: L240 # ReadyEvent supplies the static pre-residency ceiling. NativeBackend's; L276 @property; L339 getattr(self.backend.runtime, "restart_count", 0); L433 max_context = self._serving_context() if check_context else None; +2 additional hunks.
- Upstream delta: L18 from .chat_format import REASONING_EFFORTS; L38 from .tokenization import PromptTokenizer, tokenizable, unquoted; L49 removed: MIN_FLOAT32_SUBNORMAL = float.fromhex("0x1p-149"); L55 removed: # The sampling numbers a request may set: each with its default, the value; +36 additional hunks.
- Planning disposition: Public serving/Swift/CLI union with effective capacity, passive readiness and exact fixture assertions.

## `server/metrics.py` — S5

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `1098f3fb583fa3d0d8a7ae5caa376a72f6eb7472` / `12ea138c31a7139f222483018eb6668dd3888423` / `293707bdcae14279b68b34adb309e60356175830`.
- Captured worktree blob: `81fa30602b9c51f770b625875778bb276c02f6d7`.
- Battery delta: L29 "splash_control_ready": ("control_ready",),; L252 disk = status.get("disk"); L279 lines.extend(.
- Upstream delta: L111 "splash_disk_spilled_kv_read_bytes_total": ("disk", "spilled_kv_read_bytes"),; L114 "splash_disk_written_last_hour_bytes": ("disk", "written_last_hour_bytes"),; L284 "prompt_tokens_details": {.
- Planning disposition: Public serving/Swift/CLI union with effective capacity, passive readiness and exact fixture assertions.

## `server/protocol.py` — S1

- Classification: conflict.
- Tree blob IDs (base / Battery / upstream): `b0e9944786d33a9a9014afef48d98924b403cabf` / `0cc63b2b73837ef5b39e6ec91c1a78445c6b8b4b` / `9143e9440e4df38a2eb76f2d248565538358bd44`.
- Captured worktree blob: `50ab6dd4ca79f65cd0e41c9e70ffccf69170933b`.
- Battery delta: L19 PROTOCOL_VERSION = 14; L59 _START = struct.Struct("<QIII"); L80 assert _START.size == 20; L355 # Context advertised at initial readiness; current request capacity is in StartEvent.; +3 additional hunks.
- Upstream delta: L19 PROTOCOL_VERSION = 16; L43 # The parent of a mask request's first simulation token, its tree's root.; L55 _REQUEST = struct.Struct(_REQUEST_HEAD.format + "IIIffIffffQIIIQQIIII"); L59 # Request id, mask request id, mask words, forced token words.; +34 additional hunks.
- Planning disposition: Candidate v17, StartEvent 26 bytes, strict capacity/enum/bool validation, forced masks.
- Conflict stage IDs (1/2/3): `b0e9944786d33a9a9014afef48d98924b403cabf`, `9143e9440e4df38a2eb76f2d248565538358bd44`, `0cc63b2b73837ef5b39e6ec91c1a78445c6b8b4b`.

## `server/runtime.py` — S5

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `cf3e078dd33b618369656bf514419d9dcfb02e77` / `b423ec1de995e1bc089d60032e434400c2857684` / `7cae4834adc52077c2ae065eae97db7d801d0216`.
- Captured worktree blob: `e03a50751113cbb290e11a989a96600fe3e9cf83`.
- Battery delta: L618 def readiness(self) -> wire.ReadyEvent | None:; L625 """Whether the native process is live and completed its one handshake..
- Upstream delta: L145 # A mask request's masks and its forced tokens (wire.MaskResponseFrame).; L544 # The attempt start() began, until a wait takes it. It is the first; L658 def start(self) -> None:; L854 def _ensure_process(self, timeout: float | None = None, wait: bool = True) -> None:; +11 additional hunks.
- Planning disposition: Public serving/Swift/CLI union with effective capacity, passive readiness and exact fixture assertions.

## `server/serve_options.py` — S5

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `d4a17d123fb796b5ab756043b4fb6c3029550b2f` / `9ec501d9060d688fc14a4c69e6249605b523293a` / `ff3f9150d61cbbf49d03dabd50ffd3fb6413e0e5`.
- Captured worktree blob: `017644baa7a8c500f40e8aec8fbfc2596b05659b`.
- Battery delta: L469 "--pause-on-battery",.
- Upstream delta: L18 from . import images, origins, request_fields, unix_socket; L21 from .protocol import MAX_THINKING_END_TOKENS, SAMPLING_FIELDS; L32 # The requests the engine decodes at once unless --max-concurrent-requests; L205 def parse_chat_template_file(value):; +19 additional hunks.
- Planning disposition: Public serving/Swift/CLI union with effective capacity, passive readiness and exact fixture assertions.

## `server/server.py` — S5

- Classification: combined auto-merge.
- Tree blob IDs (base / Battery / upstream): `e05f3262d327122e2cba5fdbdf62e1e77f150f26` / `ae2854120e306474384d51c24867ceed5614cae8` / `7430f2dd46580e25084558be22d784095d202eff`.
- Captured worktree blob: `05cbfdd6779442756ef9f7186dc35f5fef988587`.
- Battery delta: L564 "max_model_len": self.app.configured_context_ceiling,; L1218 if args.pause_on_battery:.
- Upstream delta: L27 removed: from transformers import AutoTokenizer; L30 from . import dialects, json_codec, serve_options, serve_record, unix_socket; L38 from .chat_templates import ChatTemplateError, ChatTemplates, read_template_file; L62 socket_hosts,; +35 additional hunks.
- Planning disposition: Public serving/Swift/CLI union with effective capacity, passive readiness and exact fixture assertions.
