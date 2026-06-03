import 'dart:io';

import 'package:flutter/material.dart';

class ProductImage extends StatelessWidget {

  final String? url;

  const ProductImage({super.key, this.url});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 10, right: 10, top: 10),
      child: Container(
        decoration: _buildBoxDecoration(),
        width: double.infinity,
        height: 450,
        child: ClipRRect(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(45), 
            topRight: Radius.circular(45)
          ),
          child: Stack(
            children: [
              url != null && url!.isNotEmpty
                ? FadeInImage(
                    placeholder: AssetImage('assets/jar-loading.gif'),
                    image: NetworkImage(url!),
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                    fadeInDuration: Duration(milliseconds: 150),
                  )
                : Image(
                    image: AssetImage('assets/no-image.png'),
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                  ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                height: 120,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black26,
                      ]
                    )
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  BoxDecoration _buildBoxDecoration() => BoxDecoration(
    color: Colors.red,
    borderRadius: BorderRadius.only(
      topLeft: Radius.circular(45), 
      topRight: Radius.circular(45)
    ),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.05),
        blurRadius: 10,
        offset: Offset(0, 5)
      )
    ]
  );

  Widget getImage(String? picture) {
  if (picture == null) {
    return Image(
      image: AssetImage('assets/no-image.png'),
      fit: BoxFit.cover,
    );
  }

  if (picture.startsWith('http')) {
    return FadeInImage(
      image: NetworkImage(picture),
      placeholder: AssetImage('assets/jar-loading.gif'),
      fit: BoxFit.cover,
    );
  }

  return Image.file(
    File(picture),
    fit: BoxFit.cover,
  );
}

}