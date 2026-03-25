import 'dart:convert';
import 'package:egm/constants/constants.dart';
import 'package:egm/model/VoterModel.dart';
import 'package:egm/model/candidate_model.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:loader_overlay/loader_overlay.dart';

class VotePage extends StatefulWidget {
  const VotePage({Key? key}) : super(key: key);

  @override
  State<VotePage> createState() => _VotePageState();
}

class _VotePageState extends State<VotePage> with SingleTickerProviderStateMixin {
  // ── UJE Brand Colors ───────────────────────────────
  static const _blue   = Color(0xFF1B5AA8);
  static const _gold   = Color(0xFFC9A227);
  static const _navy   = Color(0xFF1A1A2E);
  static const _bg     = Color(0xFFF5F7FA);

  // ── Controllers & State ────────────────────────────
  final TextEditingController voterController = TextEditingController();
  late AnimationController _fadeCtrl;
  late Animation<double>   _fadeAnim;

  VoterModel voterModel  = VoterModel();
  List      resolutions  = [];
  List<CandidateModel> candidates = [];

  String cdsString   = "";
  String meetingInfo = "";
  String name        = "";
  String shares      = "";
  String regStatus   = "";
  String company     = "";
  String responseVoteMessage = "";

  bool isVisible = false;
  int  onSelected = 0;

  // ── Lifecycle ──────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeIn);
  }

  @override
  void dispose() {
    voterController.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  // ── API Calls ──────────────────────────────────────
  void _clearAll() {
    setState(() {
      isVisible  = false;
      resolutions.clear();
      voterController.clear();
      cdsString = meetingInfo = name = shares = regStatus = company = "";
    });
    _fadeCtrl.reset();
  }

  Future<void> handleVote(String voteCode) async {
    try {
      final response = await http.post(
        Uri.parse('${api}Home/getVoteDetails'),
        body: {"cdsNo": voteCode},
      );

      // hide overlay as soon as we have a response
      try { context.loaderOverlay.hide(); } catch (_) {}

      if (response.statusCode == 200 || response.statusCode == 400) {
        final responseJson = json.decode(response.body);
        final code = responseJson[0]["responseCode"];

        if (code == 4 || code == 2) {
          _toast(responseJson[0]["responseMessage"], Colors.redAccent);
        } else if (code == 6) {
          voterModel = VoterModel.fromJson(responseJson[0]);
          resolutions.clear();
          for (int i = 0; i < responseJson[0]["resItem"].length; i++) {
            resolutions.add(responseJson[0]["resItem"][i]);
          }
          setState(() {
            cdsString   = "${voterModel.cDSNo}";
            meetingInfo = "${voterModel.meetingInfo}";
            name        = "${voterModel.names}";
            shares      = "${voterModel.shares}";
            regStatus   = "${voterModel.regStatus}";
            company     = "${voterModel.company}";
            isVisible   = true;
          });
          _fadeCtrl.forward();
        }
      } else {
        _toast("Failed to retrieve data", Colors.redAccent);
      }
    } catch (e) {
      // ensure overlay is hidden on exceptions
      try { context.loaderOverlay.hide(); } catch (_) {}
      debugPrint('handleVote error: ' + e.toString());
      _toast("Failed to retrieve data: ${e.toString()}", Colors.redAccent);
    }
  }

  Future<void> handleResolutionNumber(
      String voteCode, String resNumber, String voteType) async {
    try {
      final response = await http.post(
        Uri.parse("${api}Home/CommitVoteNormalRes"),
        body: {"cdsNo": voteCode, "ResolutionNumber": resNumber, "Vote": voteType},
      );

      final responseJson = json.decode(response.body);
      if (response.statusCode == 200 || response.statusCode == 400) {
        // prefer checking responseCode from API; treat 0 or 6 as success depending on backend
        final code = responseJson is List && responseJson.isNotEmpty
            ? responseJson[0]["responseCode"]
            : null;

        final message = responseJson is List && responseJson.isNotEmpty
            ? (responseJson[0]["responseMessage"] ?? responseJson[0]["responseMesssage"] ?? "")
            : "";

        if (code == 0 || code == 6) {
          // update local model so UI reflects the voted state
          _toast(message.isNotEmpty ? message : "Vote recorded", _blue);
          setState(() {
            responseVoteMessage = message.toString();
            if (voterModel.resItem != null) {
              for (var r in voterModel.resItem!) {
                if (r.resNo == resNumber) {
                  r.resExistingVote = voteType; // e.g., "1" for Yes, "2" for No
                  break;
                }
              }
            }
          });
        } else {
          _toast(message.isNotEmpty ? message : "Vote failed", Colors.redAccent);
        }
      } else {
        _toast("Failed to submit vote", Colors.redAccent);
      }
    } catch (e) {
      debugPrint('handleResolutionNumber error: ' + e.toString());
      _toast("Vote failed: ${e.toString()}", Colors.redAccent);
    } finally {
      // hide overlay if it was shown by the caller
      try { context.loaderOverlay.hide(); } catch (_) {}
    }
  }

  Future<List<CandidateModel>> getCandidateList(
      String resoNumber, String voterCode) async {
    List<CandidateModel> list = [];
    try {
      final response = await http.post(
        Uri.parse("${api}Home/getCandidateList"),
        body: {"resNo": resoNumber, "cdsNo": voterCode},
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body) as List;
        for (Map<String, dynamic> i in data) {
          list.add(CandidateModel.fromJson(i));
        }

        // Merge local voted state (if we already have the voterModel with resItem)
        if (voterModel.resItem != null) {
          for (var c in list) {
            final match = voterModel.resItem!.firstWhere(
                (r) => r.resNo == c.resNo,
                orElse: () => ResItem());
            if (match.resNo != null && match.resExistingVote != null) {
              c.resExistingVote = match.resExistingVote;
            }
          }
        }
      }
    } catch (e) {
      debugPrint(e.toString());
    }
    return list;
  }

  Future<void> postCandidateVote(String voteNumber, String orderNumber,
      String resolutionNumber, String voteType) async {
    try {
      final response = await http.post(
        Uri.parse("${api}Home/CommitVoteElectionRes"),
        body: {
          "cdsNo": voteNumber,
          "VoteType": voteType,
          "ResolutionNumber": resolutionNumber,
          "Vote": orderNumber,
        },
      );
      final responseJson = json.decode(response.body);
      final code = responseJson is List && responseJson.isNotEmpty
          ? responseJson[0]["responseCode"]
          : null;
      final message = responseJson is List && responseJson.isNotEmpty
          ? (responseJson[0]["responseMessage"] ?? "")
          : "";

      if ((response.statusCode == 200 || response.statusCode == 400) &&
          (code == 0 || code == 6)) {
        _toast(message.isNotEmpty ? message : "Vote recorded", _blue);
        setState(() {
          responseVoteMessage = message;
          // mark the resolution as voted locally so the resolutions list shows the tick
          if (voterModel.resItem != null) {
            for (var r in voterModel.resItem!) {
              if (r.resNo == resolutionNumber) {
                r.resExistingVote = "1"; // mark as voted
                break;
              }
            }
          }
        });
      } else {
        _toast("Vote Failed: ${message}", Colors.redAccent);
      }
    } catch (e) {
      debugPrint('postCandidateVote error: ' + e.toString());
      _toast("Vote failed: ${e.toString()}", Colors.redAccent);
    } finally {
      try { context.loaderOverlay.hide(); } catch (_) {}
    }
  }

  void _toast(String msg, Color bg) {
    Fluttertoast.showToast(
      msg: msg,
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: bg,
      textColor: Colors.white,
      fontSize: 13.0,
    );
  }

  // ── Build ──────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final w            = MediaQuery.of(context).size.width;
    final isTablet     = w > 600;
    final contentWidth = isTablet ? 620.0 : double.infinity;

    return LoaderOverlay(
      child: Scaffold(
        backgroundColor: _bg,
        appBar: AppBar(
          elevation: 0,
          backgroundColor: _blue,
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            "UJE AGM — VOTE",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
              letterSpacing: 1.8,
            ),
          ),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: contentWidth),
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: isTablet ? 36 : 20,
                  vertical: 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // ── Search Card ──────────────────
                    _card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _cardHeader(Icons.how_to_vote_rounded, "Enter CDS Number"),
                          const SizedBox(height: 16),
                          _styledField(
                            controller: voterController,
                            label: "CDS Number",
                            hint: "Enter your cds number",
                            icon: Icons.vpn_key_outlined,
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: _actionButton(
                                  label: "SUBMIT",
                                  icon: Icons.send_rounded,
                                  color: _blue,
                                  onPressed: () {
                                    if (voterController.text.trim().isEmpty) {
                                      _toast("Please enter cds number", Colors.redAccent);
                                      return;
                                    }
                                    context.loaderOverlay.show();
                                    handleVote(voterController.text.trim());
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _actionButton(
                                  label: "CLEAR",
                                  icon: Icons.refresh_rounded,
                                  color: Colors.redAccent,
                                  onPressed: _clearAll,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // ── Shareholder Info Card ─────────
                    if (isVisible) ...[
                      const SizedBox(height: 16),
                      FadeTransition(
                        opacity: _fadeAnim,
                        child: _card(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _cardHeader(Icons.person_outline_rounded, "Shareholder Details"),
                              const SizedBox(height: 12),
                              Divider(color: _gold.withOpacity(0.4)),
                              const SizedBox(height: 8),
                              if (isTablet)
                                Wrap(
                                  spacing: 16,
                                  runSpacing: 8,
                                  children: [
                                    _detailChip("Name", name),
                                    _detailChip("CDS No", cdsString),
                                    _detailChip("Company", company),
                                    _detailChip("Shares", shares),
                                    _detailChip("Status", regStatus),
                                  ],
                                )
                              else
                                Column(
                                  children: [
                                    _detailRow("Name", name),
                                    _detailRow("CDS No", cdsString),
                                    _detailRow("Company", company),
                                    _detailRow("Shares", shares),
                                    _detailRow("Status", regStatus),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      ),

                      // ── Resolutions List ─────────────
                      const SizedBox(height: 16),
                      FadeTransition(
                        opacity: _fadeAnim,
                        child: _card(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _cardHeader(Icons.list_alt_rounded, "Resolutions"),
                              const SizedBox(height: 12),
                              Divider(color: _gold.withOpacity(0.4)),
                              const SizedBox(height: 8),
                              ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: voterModel.resItem!.length,
                                separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                                itemBuilder: (context, index) {
                                  final item = voterModel.resItem![index];
                                  return _voteTile(
                                    context,
                                    item.resText!,
                                    item.resType!,
                                    item.resNo!,
                                    item.resExistingVote ?? "",
                                    isTablet,
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Widgets ────────────────────────────────────────

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _cardHeader(IconData icon, String title) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _blue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: _blue, size: 20),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
            color: _navy,
          ),
        ),
      ],
    );
  }

  Widget _styledField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: _blue),
        filled: true,
        fillColor: const Color(0xFFF9FAFB),
        labelStyle: const TextStyle(color: Colors.grey),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _blue, width: 2),
        ),
      ),
    );
  }

  Widget _actionButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      height: 48,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, color: Colors.white, size: 18),
        label: Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
            color: Colors.white,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          elevation: 3,
          shadowColor: color.withOpacity(0.4),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  /// Tablet: pill chip
  Widget _detailChip(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: _bg,
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: _gold.withOpacity(0.5)),
      ),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(color: _navy, fontSize: 13),
          children: [
            TextSpan(
              text: "$label  ",
              style: const TextStyle(
                  fontWeight: FontWeight.bold, color: Colors.grey),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }

  /// Phone: label + value row
  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: const TextStyle(
                  fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                  fontWeight: FontWeight.w600, color: _navy, fontSize: 13),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _voteTile(BuildContext context, String voteDetails, String type,
      String resNumber, String resExistingVote, bool isTablet) {
    final isNormal = type == "Normal Resolution";

    return Container(
      decoration: BoxDecoration(
        color: _bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      padding: const EdgeInsets.all(12),
      child: isTablet
          ? Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _resBadge(resNumber),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              voteDetails,
              style: const TextStyle(fontSize: 13, color: _navy),
            ),
          ),
          const SizedBox(width: 12),
          isNormal
              ? _normalVoteButtons(resNumber, resExistingVote)
              : _electButton(context, voteDetails, resNumber, resExistingVote),
        ],
      )
          : Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _resBadge(resNumber),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  voteDetails,
                  style: const TextStyle(fontSize: 12.5, color: _navy),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          isNormal
              ? _normalVoteButtons(resNumber, resExistingVote)
              : _electButton(context, voteDetails, resNumber, resExistingVote),
        ],
      ),
    );
  }

  Widget _resBadge(String resNumber) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _gold.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _gold.withOpacity(0.4)),
      ),
      child: Text(
        resNumber,
        style: const TextStyle(
          color: _gold,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _normalVoteButtons(String resNumber, String resExistingVote) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _voteBtn(
          label: "Yes",
          icon: Icons.thumb_up_rounded,
          color: _blue,
          selected: resExistingVote == "1",
          onPressed: () =>
              handleResolutionNumber(voterController.text, resNumber, "1"),
        ),
        const SizedBox(width: 6),
        // _voteBtn(
        //   label: "Abstain",
        //   icon: Icons.remove_circle_outline_rounded,
        //   color: Colors.amber.shade700,
        //   selected: resExistingVote == "3",
        //   onPressed: () =>
        //       handleResolutionNumber(voterController.text, resNumber, "3"),
        // ),
        const SizedBox(width: 6),
        _voteBtn(
          label: "No",
          icon: Icons.thumb_down_rounded,
          color: Colors.redAccent,
          selected: resExistingVote == "2",
          onPressed: () =>
              handleResolutionNumber(voterController.text, resNumber, "2"),
        ),
      ],
    );
  }

  Widget _voteBtn({
    required String label,
    required IconData icon,
    required Color color,
    required bool selected,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(
        selected ? Icons.check_circle_rounded : icon,
        size: 15,
        color: Colors.white,
      ),
      label: Text(
        label,
        style: const TextStyle(fontSize: 11, color: Colors.white),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: selected ? color : color.withOpacity(0.55),
        elevation: selected ? 4 : 1,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  Widget _electButton(BuildContext context, String voteDetails, String resNumber, String resExistingVote) {
    final voted = resExistingVote == "1";
    return ElevatedButton.icon(
      onPressed: () => showCandidateListDialog(
          context, voterController.text, voteDetails, resNumber),
      icon: Icon(voted ? Icons.check_circle_rounded : Icons.how_to_vote_outlined, size: 16, color: Colors.white),
      label: Text(
        voted ? "Voted" : "Elect",
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: voted ? _blue : _gold,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  // ── Candidate Dialog ───────────────────────────────
  Future<void> showCandidateListDialog(BuildContext context, String voteCode,
      String resolution, String resNumber) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        final isTablet = MediaQuery.of(context).size.width > 600;
        return LoaderOverlay(
          child: AlertDialog(
            shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.ballot_outlined, color: _blue, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    resolution,
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: _navy),
                  ),
                ),
              ],
            ),
            content: SizedBox(
              height: isTablet ? 360 : 260,
              width: isTablet ? 500 : 320,
              child: FutureBuilder<List<CandidateModel>>(
                future: getCandidateList(resNumber, voteCode),
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(
                      child: CircularProgressIndicator(color: _blue),
                    );
                  }
                  if (snapshot.data == null || snapshot.data!.isEmpty) {
                    return const Center(child: Text("No candidates found."));
                  }
                  return ListView.separated(
                    itemCount: snapshot.data!.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final c = snapshot.data![index];
                      return _candidateItem(
                        context,
                        c.nomineeName!,
                        voteCode,
                        c.orderNumber!,
                        c.resNo!,
                        c.resExistingVote ?? "",
                      );
                    },
                  );
                },
              ),
            ),
            actions: [
              TextButton.icon(
                icon: const Icon(Icons.close, size: 16),
                label: const Text("Cancel"),
                onPressed: () {
                  candidates.clear();
                  Navigator.of(context).pop();
                },
                style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _candidateItem(
      BuildContext context,
      String nomineeName,
      String voteCode,
      String orderNumber,
      String resolutionNumber,
      String resExistingVote,
      ) {
    final voted = resExistingVote == "1";
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: voted ? _blue.withOpacity(0.08) : _bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: voted ? _blue : const Color(0xFFE0E0E0),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.person_outline, color: _navy, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              nomineeName,
              style: const TextStyle(
                  fontWeight: FontWeight.w600, fontSize: 13, color: _navy),
            ),
          ),
          ElevatedButton.icon(
            onPressed: () {
              context.loaderOverlay.show();
              postCandidateVote(
                voterController.text,
                orderNumber,
                resolutionNumber,
                voted ? "1" : "2",
              );
              Future.delayed(const Duration(seconds: 1),
                      () => Navigator.of(context).pop());
            },
            icon: Icon(
              voted ? Icons.check_circle_rounded : Icons.how_to_vote_outlined,
              size: 15,
              color: Colors.white,
            ),
            label: Text(
              voted ? "Voted" : "Vote",
              style: const TextStyle(fontSize: 12, color: Colors.white),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: voted ? _blue : _gold,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ],
      ),
    );
  }
}
