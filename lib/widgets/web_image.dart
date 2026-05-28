import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../theme/app_theme.dart';

class WebImage extends StatelessWidget {
  final String? url; final double width; final double height; final BoxFit fit; final IconData? placeholderIcon;
  const WebImage({Key? key, this.url, this.width=100, this.height=100, this.fit=BoxFit.cover, this.placeholderIcon}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    if (url == null || url!.isEmpty) return _placeholder();
    return CachedNetworkImage(imageUrl: url!, width: width, height: height, fit: fit, placeholder: (_,__)=>_placeholder(), errorWidget: (_,__,___)=>_placeholder());
  }
  Widget _placeholder() => Container(width: width, height: height, decoration: BoxDecoration(color: AppTheme.cafeCrema, borderRadius: BorderRadius.circular(8)), child: Icon(placeholderIcon??Icons.coffee, size: width*0.5, color: AppTheme.cafeClaro));
}