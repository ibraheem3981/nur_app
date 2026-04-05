import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'dart:ui' as ui;
import 'dart:io';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class ContentCard extends StatefulWidget {
  final String arabic;
  final String translation;
  final String subtitle;
  final String tag;
  final bool isFavorited;
  final VoidCallback onFavTap;
  final Color accentColor;
  final bool showNarrator;
  final String? narrator;

  const ContentCard({
    super.key,
    required this.arabic,
    required this.translation,
    required this.subtitle,
    required this.tag,
    required this.isFavorited,
    required this.onFavTap,
    required this.accentColor,
    this.showNarrator = false,
    this.narrator,
  });

  @override
  State<ContentCard> createState() => _ContentCardState();
}

class _ContentCardState extends State<ContentCard> {
  final GlobalKey _globalKey = GlobalKey();
  bool _isSharing = false;

  Future<void> _shareImage() async {
    setState(() {
      _isSharing = true;
    });

    // Wait for the UI to update and hide icons
    await Future.delayed(const Duration(milliseconds: 100));

    try {
      RenderRepaintBoundary boundary = _globalKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData != null) {
        final directory = await getTemporaryDirectory();
        final imagePath = '${directory.path}/shared_content_${DateTime.now().millisecondsSinceEpoch}.png';
        final file = File(imagePath);
        await file.writeAsBytes(byteData.buffer.asUint8List());
        await Share.shareXFiles([XFile(imagePath)], text: '${widget.subtitle} - Nur App');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not share image.')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSharing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      key: _globalKey,
      child: Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF142B1E),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: widget.accentColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: widget.accentColor.withValues(alpha: 0.15),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Arabic text
          Text(
            widget.arabic,
            textAlign: TextAlign.right,
            style: GoogleFonts.amiri(
              fontSize: 24,
              color: const Color(0xFFEAD89C),
              height: 1.8,
            ),
          ),
          const SizedBox(height: 16),
          const Divider(color: Color(0xFF2D6A4F), thickness: 0.5),
          const SizedBox(height: 14),

          // Translation
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              widget.translation,
              style: GoogleFonts.lato(
                fontSize: 15,
                color: Colors.white,
                height: 1.6,
              ),
            ),
          ),

          if (widget.showNarrator && widget.narrator != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Narrated by: ${widget.narrator}',
                style: GoogleFonts.lato(
                  fontSize: 12,
                  color: const Color(0xFF8FB49A),
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],

          const SizedBox(height: 16),

          // Bottom row
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: widget.accentColor.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  widget.tag,
                  style: GoogleFonts.lato(
                    fontSize: 11,
                    color: const Color(0xFFD4AF37),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    widget.subtitle,
                    style: GoogleFonts.lato(
                      fontSize: 12,
                      color: const Color(0xFF8FB49A),
                    ),
                    maxLines: 1,
                  ),
                ),
              ),
              if (!_isSharing) ...[
                const SizedBox(width: 16),
                // Copy button
                GestureDetector(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: '${widget.arabic}\n\n${widget.translation}\n— ${widget.subtitle}'));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Copied to clipboard'),
                        duration: Duration(seconds: 1),
                        backgroundColor: Color(0xFF2D6A4F),
                      ),
                    );
                  },
                  child: const Icon(Icons.copy_outlined, color: Color(0xFF8FB49A), size: 18),
                ),
                const SizedBox(width: 14),
                // Share button
                GestureDetector(
                  onTap: _shareImage,
                  child: const Icon(Icons.share_outlined, color: Color(0xFF8FB49A), size: 18),
                ),
                const SizedBox(width: 14),
                // Favorite button
                GestureDetector(
                  onTap: widget.onFavTap,
                  child: Icon(
                    widget.isFavorited ? Icons.bookmark : Icons.bookmark_outline,
                    color: widget.isFavorited ? const Color(0xFFD4AF37) : const Color(0xFF8FB49A),
                    size: 20,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    ),
    );
  }
}
