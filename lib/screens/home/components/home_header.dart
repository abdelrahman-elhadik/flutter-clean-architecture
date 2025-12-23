import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shop_app/providers/notification_provider.dart';
import 'package:shop_app/screens/notifications/notifications_screen.dart';
import 'package:shop_app/screens/cart/cart_screen.dart';
import '../../../size_config.dart';
import 'icon_btn_with_counter.dart';
import 'search_field.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          EdgeInsets.symmetric(horizontal: getProportionateScreenWidth(20)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const SearchField(),
          IconBtnWithCounter(
            svgSrc: "assets/icons/Cart Icon.svg",
            press: () => Navigator.pushNamed(context, CartScreen.routeName),
          ),
          Consumer<NotificationProvider>(
            builder: (context, notificationProvider, child) => IconBtnWithCounter(
              svgSrc: "assets/icons/Bell.svg",
              numOfitem: notificationProvider.unreadCount,
              press: () => Navigator.pushNamed(context, NotificationsScreen.routeName),
            ),
          ),
        ],
      ),
    );
  }
}
