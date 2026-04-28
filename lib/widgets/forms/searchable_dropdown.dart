// // // lib/widgets/forms/searchable_dropdown.dart
// // import 'package:flutter/material.dart';
// //
// // class SearchableDropdown<T> extends StatefulWidget {
// //   final String hintText;
// //   final Future<List<T>> Function(String) onSearch;
// //   final void Function(T) onSelected;
// //   final Widget Function(T) itemBuilder;
// //   final String Function(T)? displayValue;
// //
// //   const SearchableDropdown({
// //     super.key,
// //     required this.hintText,
// //     required this.onSearch,
// //     required this.onSelected,
// //     required this.itemBuilder,
// //     this.displayValue,
// //   });
// //
// //   @override
// //   State<SearchableDropdown<T>> createState() => _SearchableDropdownState<T>();
// // }
// //
// // class _SearchableDropdownState<T> extends State<SearchableDropdown<T>> {
// //   final TextEditingController _controller = TextEditingController();
// //   final FocusNode _focusNode = FocusNode();
// //
// //   List<T> _results = [];
// //   bool _isLoading = false;
// //   bool _isOpen = false;
// //   T? _selectedItem;
// //
// //   @override
// //   void dispose() {
// //     _controller.dispose();
// //     _focusNode.dispose();
// //     super.dispose();
// //   }
// //
// //   Future<void> _search(String query) async {
// //     if (query.length < 2) {
// //       setState(() => _results = []);
// //       return;
// //     }
// //
// //     setState(() => _isLoading = true);
// //
// //     try {
// //       final results = await widget.onSearch(query);
// //       setState(() => _results = results);
// //     } finally {
// //       setState(() => _isLoading = false);
// //     }
// //   }
// //
// //   void _selectItem(T item) {
// //     setState(() {
// //       _selectedItem = item;
// //       _isOpen = false;
// //       _results = []; // 🔥 clear dropdown list
// //     });
// //
// //     _controller.text = widget.displayValue != null
// //         ? widget.displayValue!(item)
// //         : item.toString();
// //
// //     widget.onSelected(item);
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return Column(
// //       children: [
// //         TextFormField(
// //           controller: _controller,
// //           focusNode: _focusNode,
// //           decoration: InputDecoration(
// //             hintText: widget.hintText,
// //             prefixIcon: const Icon(Icons.search),
// //             suffixIcon: _isLoading
// //                 ? const SizedBox(
// //               width: 20,
// //               height: 20,
// //               child: Padding(
// //                 padding: EdgeInsets.all(12),
// //                 child: CircularProgressIndicator(strokeWidth: 2),
// //               ),
// //             )
// //                 : _controller.text.isNotEmpty
// //                 ? IconButton(
// //               icon: const Icon(Icons.clear),
// //               onPressed: () {
// //                 _controller.clear();
// //                 setState(() {
// //                   _results = [];
// //                   _selectedItem = null;
// //                 });
// //               },
// //             )
// //                 : null,
// //           ),
// //           onChanged: (value) {
// //             setState(() => _isOpen = true);
// //             _search(value);
// //           },
// //           onTap: () {
// //             setState(() => _isOpen = true);
// //           },
// //         ),
// //         if (_isOpen && _results.isNotEmpty)
// //           Container(
// //             constraints: const BoxConstraints(maxHeight: 300),
// //             margin: const EdgeInsets.only(top: 4),
// //             decoration: BoxDecoration(
// //               color: Theme.of(context).cardColor,
// //               borderRadius: BorderRadius.circular(12),
// //               boxShadow: [
// //                 BoxShadow(
// //                   color: Colors.black.withOpacity(0.1),
// //                   blurRadius: 8,
// //                   offset: const Offset(0, 4),
// //                 ),
// //               ],
// //             ),
// //             child: ListView.builder(
// //               shrinkWrap: true,
// //               itemCount: _results.length,
// //               itemBuilder: (context, index) {
// //                 final item = _results[index];
// //                 // return ListTile(
// //                 //   onTap: () => _selectItem(item),
// //                 //   title: widget.itemBuilder(item),
// //                 // );
// //                 return InkWell(
// //                   onTap: () => _selectItem(item),
// //                   child: widget.itemBuilder(item),
// //                 );
// //               },
// //             ),
// //           ),
// //       ],
// //     );
// //   }
// // }
// // lib/widgets/forms/searchable_dropdown.dart
// // Updated with showInitialResults and initialResults parameters
//
// import 'package:flutter/material.dart';
//
// class SearchableDropdown<T> extends StatefulWidget {
//   final String hintText;
//   final Future<List<T>> Function(String) onSearch;
//   final void Function(T) onSelected;
//   final Widget Function(T) itemBuilder;
//   final String Function(T)? displayValue;
//
//   // 🔥 NEW: Show initial results when dropdown opens without typing
//   final bool showInitialResults;
//   final List<T>? initialResults;
//
//   const SearchableDropdown({
//     super.key,
//     required this.hintText,
//     required this.onSearch,
//     required this.onSelected,
//     required this.itemBuilder,
//     this.displayValue,
//     this.showInitialResults = false,
//     this.initialResults,
//   });
//
//   @override
//   State<SearchableDropdown<T>> createState() => _SearchableDropdownState<T>();
// }
//
// class _SearchableDropdownState<T> extends State<SearchableDropdown<T>> {
//   final TextEditingController _controller = TextEditingController();
//   final FocusNode _focusNode = FocusNode();
//
//   List<T> _results = [];
//   bool _isLoading = false;
//   bool _isOpen = false;
//   T? _selectedItem;
//
//   @override
//   void dispose() {
//     _controller.dispose();
//     _focusNode.dispose();
//     super.dispose();
//   }
//
//   Future<void> _search(String query) async {
//     // 🔥 If query is empty and showInitialResults is true, show initial results
//     if (query.isEmpty && widget.showInitialResults && widget.initialResults != null) {
//       setState(() => _results = widget.initialResults!);
//       return;
//     }
//
//     if (query.length < 2) {
//       setState(() => _results = []);
//       return;
//     }
//
//     setState(() => _isLoading = true);
//
//     try {
//       final results = await widget.onSearch(query);
//       setState(() => _results = results);
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }
//
//   void _selectItem(T item) {
//     setState(() {
//       _selectedItem = item;
//       _isOpen = false;
//       _results = [];
//     });
//
//     _controller.text = widget.displayValue != null
//         ? widget.displayValue!(item)
//         : item.toString();
//
//     widget.onSelected(item);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         TextFormField(
//           controller: _controller,
//           focusNode: _focusNode,
//           decoration: InputDecoration(
//             hintText: widget.hintText,
//             prefixIcon: const Icon(Icons.search),
//             suffixIcon: _isLoading
//                 ? const SizedBox(
//               width: 20,
//               height: 20,
//               child: Padding(
//                 padding: EdgeInsets.all(12),
//                 child: CircularProgressIndicator(strokeWidth: 2),
//               ),
//             )
//                 : _controller.text.isNotEmpty
//                 ? IconButton(
//               icon: const Icon(Icons.clear),
//               onPressed: () {
//                 _controller.clear();
//                 setState(() {
//                   _results = [];
//                   _selectedItem = null;
//                 });
//               },
//             )
//                 : null,
//           ),
//           onChanged: (value) {
//             setState(() => _isOpen = true);
//             _search(value);
//           },
//           onTap: () {
//             _controller.clear();
//             setState(() => _isOpen = true);
//             // 🔥 Show initial results when tapped and showInitialResults is true
//             if (widget.showInitialResults && widget.initialResults != null && _controller.text.isEmpty) {
//               setState(() => _results = widget.initialResults!);
//             }
//           },
//         ),
//         if (_isOpen && _results.isNotEmpty)
//           Container(
//             constraints: const BoxConstraints(maxHeight: 300),
//             margin: const EdgeInsets.only(top: 4),
//             decoration: BoxDecoration(
//               color: Theme.of(context).cardColor,
//               borderRadius: BorderRadius.circular(12),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.1),
//                   blurRadius: 8,
//                   offset: const Offset(0, 4),
//                 ),
//               ],
//             ),
//             child: ListView.builder(
//               shrinkWrap: true,
//               itemCount: _results.length,
//               itemBuilder: (context, index) {
//                 final item = _results[index];
//                 return InkWell(
//                   onTap: () => _selectItem(item),
//                   child: widget.itemBuilder(item),
//                 );
//               },
//             ),
//           ),
//       ],
//     );
//   }
// }



// lib/widgets/forms/searchable_dropdown.dart
// SIMPLEST POSSIBLE VERSION THAT DEFINITELY WORKS

import 'package:flutter/material.dart';

class SearchableDropdown<T> extends StatefulWidget {
  final String hintText;
  final Future<List<T>> Function(String) onSearch;
  final void Function(T)? onSelected;
  final Widget Function(T) itemBuilder;
  final String Function(T)? displayValue;
  final bool showInitialResults;
  final bool canBeLocked;
  final List<T>? initialResults;

  const SearchableDropdown({
    super.key,
    required this.hintText,
    required this.onSearch,
    required this.onSelected,
    required this.itemBuilder,
    this.displayValue,
    this.showInitialResults = false,
    this.canBeLocked = false,
    this.initialResults,
  });

  @override
  State<SearchableDropdown<T>> createState() => _SearchableDropdownState<T>();
}

class _SearchableDropdownState<T> extends State<SearchableDropdown<T>> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  List<T> _results = [];
  bool _isLoading = false;
  T? _selectedItem;

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _search(String query) {
    if (query.isEmpty && widget.showInitialResults && widget.initialResults != null) {
      setState(() => _results = widget.initialResults!);
      return;
    }
    if (query.length < 2) {
      setState(() => _results = []);
      return;
    }
    setState(() => _isLoading = true);
    widget.onSearch(query).then((results) {
      if (mounted) setState(() { _results = results; _isLoading = false; });
    }).catchError((_) {
      if (mounted) setState(() => _isLoading = false);
    });
  }

  void _selectItem(T item) {
    print('🔥 _selectItem CALLED: ${item}');
    _controller.text = widget.displayValue?.call(item) ?? item.toString();
    _selectedItem = item;
    setState(() => _results = []);
    // widget.onSelected(item);
    widget.onSelected?.call(item);
    // widget.onSelected!(item);
    print('🔥 onSelected CALLED');
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: _controller,
          focusNode: _focusNode,
          decoration: InputDecoration(
            hintText: widget.hintText,
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _isLoading
                ? const Padding(padding: EdgeInsets.all(12), child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)))
                : _controller.text.isNotEmpty
                ? IconButton(icon: const Icon(Icons.clear), onPressed: () { _controller.clear(); _selectedItem = null; setState(() => _results = []); })
                : null,
          ),
          onChanged: _search,
          onTap: () {
            print('LOCK : ${widget.canBeLocked}');
            if(widget.canBeLocked == false) {_controller.clear();}
            if (widget.showInitialResults && widget.initialResults != null && _controller.text.isEmpty) {
              setState(() => _results = widget.initialResults!);
            }
          },
        ),
        if (_results.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))],
            ),
            constraints: const BoxConstraints(maxHeight: 250),
            child: ListView.builder(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              itemCount: _results.length,
              itemBuilder: (ctx, i) {
                final item = _results[i];
                // 🔥 Use GestureDetector instead of InkWell for more reliable tap
                return GestureDetector(
                  onTap: () {
                    print('👆 TAPPED item $i');
                    _selectItem(item);
                  },
                  child: widget.itemBuilder(item),
                );
              },
            ),
          ),
      ],
    );
  }
}