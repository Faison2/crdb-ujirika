// import 'package:flutter/material.dart';
//
//
// class VoteTile extends StatelessWidget {
//   final BuildContext context;
//   final String voteDetails;
//   final String type;
//   final String resNumber;
//   final String resExistingVote;
//   const VoteTile({Key? key, required this.context, required this.voteDetails, required this.type, required this.resNumber, required this.resExistingVote}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return type == "Normal Resolution"
//         ? Card(
//       child: SizedBox(
//           width: MediaQuery.of(context).size.width,
//           child: Padding(
//             padding: const EdgeInsets.all(2.0),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//               children: [
//                 Text(resNumber),
//                 SizedBox(
//                   width: 250,
//                   child: Text(
//                     voteDetails,
//                     style: const TextStyle(fontSize: 10.0),
//                   ),
//                 ),
//                 const SizedBox(
//                   width: 100.0,
//                 ),
//                 Padding(
//                   padding: const EdgeInsets.all(2.0),
//                   child: MaterialButton(
//                       color: Colors.green,
//                       onPressed: () {
//                         handleResolutionNumber(respRef, resNumber, "1");
//
//                         Future.delayed(const Duration(milliseconds: 500), () {
//                           setState(() {
//                             onSelected = 1;
//                           });
//                         });
//                       },
//                       child: resExistingVote == "1"
//                           ? Row(
//                         mainAxisAlignment:
//                         MainAxisAlignment.spaceEvenly,
//                         children: const [
//                           Icon(Icons.check),
//                           Text("For")
//                         ],
//                       )
//                           : const Text("For")),
//                 ),
//                 Padding(
//                   padding: const EdgeInsets.all(2.0),
//                   child: MaterialButton(
//                       color: Colors.amber,
//                       onPressed: () {
//                         handleResolutionNumber(respRef, resNumber, "3");
//
//                         Future.delayed(const Duration(milliseconds: 500), () {
//                           setState(() {
//                             onSelected = 3;
//                           });
//                         });
//                       },
//                       child: resExistingVote == "3"
//                           ? Row(
//                         mainAxisAlignment:
//                         MainAxisAlignment.spaceEvenly,
//                         children: const [
//                           Icon(Icons.check),
//                           Text("Abstain")
//                         ],
//                       )
//                           : const Text("Abstain")),
//                 ),
//                 Padding(
//                   padding: const EdgeInsets.all(2.0),
//                   child: MaterialButton(
//                       color: Colors.red,
//                       onPressed: () {
//                         handleResolutionNumber(respRef, resNumber, "2");
//
//                         Future.delayed(const Duration(milliseconds: 500), () {
//                           setState(() {
//                             onSelected = 2;
//                           });
//                         });
//                       },
//                       child: resExistingVote == "2"
//                           ? Row(
//                         mainAxisAlignment:
//                         MainAxisAlignment.spaceEvenly,
//                         children: const [
//                           Icon(Icons.check),
//                           Text("Against")
//                         ],
//                       )
//                           : const Text("Against")),
//                 ),
//               ],
//             ),
//           )),
//     )
//         : Card(
//       child: Padding(
//         padding: const EdgeInsets.all(4.0),
//         child: SizedBox(
//             width: MediaQuery.of(context).size.width,
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//               children: [
//                 Text(resNumber),
//                 SizedBox(
//                   width: 250,
//                   child: Text(
//                     (voteDetails),
//                     style: const TextStyle(fontSize: 10.0),
//                   ),
//                 ),
//                 const SizedBox(
//                   width: 90.0,
//                 ),
//                 MaterialButton(
//                     color: Colors.green,
//                     onPressed: () {
//                       context.loaderOverlay.show;
//                       getCandidateList(resNumber, voteCode);
//                       context.loaderOverlay.hide();
//                       Future.delayed(const Duration(milliseconds: 200), () {
//                         _showCandidateListDialog(
//                             context, voteCode, voteDetails);
//                       });
//                     },
//                     child: const Text("Elect")),
//                 MaterialButton(
//                     elevation: 0.0,
//                     color: Colors.white,
//                     onPressed: () {},
//                     child: const Text(
//                       "Elect",
//                       style: const TextStyle(color: Colors.white),
//                     )),
//                 MaterialButton(
//                     elevation: 0.0,
//                     color: Colors.white,
//                     onPressed: () {},
//                     child: const Text(
//                       "Elect",
//                       style: TextStyle(color: Colors.white),
//                     )),
//               ],
//             )),
//       ),
//     );;
//   }
// }
