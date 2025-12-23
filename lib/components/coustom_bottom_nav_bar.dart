import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shop_app/screens/home/home_screen.dart';
import 'package:shop_app/screens/profile/profile_screen.dart';
import 'package:shop_app/screens/chat/chat_screen.dart';
import 'package:shop_app/screens/favourite/favourite_screen.dart';

import '../constants.dart';
import '../enums.dart';

class CustomBottomNavBar extends StatelessWidget {
  const CustomBottomNavBar({
    Key? key,
    required this.selectedMenu,
  }) : super(key: key);

  final MenuState selectedMenu;

  @override
  Widget build(BuildContext context) {
    final Color inActiveIconColor = Theme.of(context).brightness == Brightness.light 
        ? const Color(0xFFB6B6B6) 
        : Colors.white54;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.light 
            ? Colors.white 
            : const Color(0xFF1E1E1E),
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, -15),
            blurRadius: 20,
            color: Theme.of(context).brightness == Brightness.light 
                ? const Color(0xFFDADADA).withOpacity(0.15)
                : Colors.black.withOpacity(0.3),
          ),
        ],
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(40),
          topRight: Radius.circular(40),
        ),
      ),
      child: SafeArea(
          top: false,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              IconButton(
                icon: SvgPicture.asset(
                  "assets/icons/Shop Icon.svg",
                  colorFilter: ColorFilter.mode(
                    MenuState.home == selectedMenu
                        ? kPrimaryColor
                        : inActiveIconColor,
                    BlendMode.srcIn,
                  ),
                ),
                onPressed: () =>
                    Navigator.pushNamed(context, HomeScreen.routeName),
              ),
              IconButton(
                icon: SvgPicture.asset(
                  "assets/icons/Heart Icon.svg",
                  colorFilter: ColorFilter.mode(
                    MenuState.favourite == selectedMenu
                        ? kPrimaryColor
                        : inActiveIconColor,
                    BlendMode.srcIn,
                  ),
                ),
                onPressed: () =>
                    Navigator.pushNamed(context, FavouriteScreen.routeName),
              ),
              IconButton(
                icon: SvgPicture.asset(
                  "assets/icons/Chat bubble Icon.svg",
                  colorFilter: ColorFilter.mode(
                    MenuState.message == selectedMenu
                        ? kPrimaryColor
                        : inActiveIconColor,
                    BlendMode.srcIn,
                  ),
                ),
                onPressed: () =>
                    Navigator.pushNamed(context, ChatScreen.routeName),
              ),
              IconButton(
                icon: SvgPicture.asset(
                  "assets/icons/User Icon.svg",
                  colorFilter: ColorFilter.mode(
                    MenuState.profile == selectedMenu
                        ? kPrimaryColor
                        : inActiveIconColor,
                    BlendMode.srcIn,
                  ),
                ),
                onPressed: () =>
                    Navigator.pushNamed(context, ProfileScreen.routeName),
              ),
            ],
          )),
    );
  }
}
