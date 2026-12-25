import 'package:flutter/material.dart';
import 'swiss_theme.dart';

/// ============================================================================
/// SWISS EDITORIAL MOTION SYSTEM FOR CAMPUSTRADE UPI YPTK PADANG
/// ============================================================================
/// Dial: ENERGY 2 / RHYTHM 2 / MOTION 2 (Purposeful Transitions & Tactile Feedback)
///
/// Motion Rules (R-19, R-31, R-39):
/// - Every animation serves a concrete UX function: spatial continuity across
///   routes, tactile affordance on cards/buttons, immediate feedback on cart
///   or wishlist state changes, and legible price recalculation.
/// - Zero endless loops or decorative pulsing (keeps attention on inventory
///   and preserves deterministic settling).
/// - Strictly honors `MediaQuery.maybeDisableAnimationsOf(context)` so users
///   with reduced-motion preferences experience instant state transitions.
class SwissMotion {
  static const Duration fast = Duration(milliseconds: 140);
  static const Duration normal = Duration(milliseconds: 220);
  static const Duration page = Duration(milliseconds: 280);
  static const Duration priceRoll = Duration(milliseconds: 260);

  static const Curve curveOut = Curves.easeOutCubic;
  static const Curve curveEmphasized = Curves.easeOutQuart;
  static const Curve curvePop = Curves.easeOutBack;

  static bool reduceMotion(BuildContext context) {
    return MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  }

  static Duration duration(BuildContext context, Duration normalDuration) {
    return reduceMotion(context) ? Duration.zero : normalDuration;
  }

  /// Standardized hero tag for product photos between Catalog, Cart, and Detail.
  static String productHeroTag(int productId, {String scope = 'catalog'}) =>
      'campustrade_product_${scope}_$productId';
}

enum SwissRouteStyle { slideRight, slideUp, scaleFade }

/// Global PageTransitionsBuilder for MaterialPageRoute across the entire app.
/// Purpose (R-19): Ensures every screen-to-screen navigation (Catalog, Detail,
/// Cart, Checkout, Orders, Profile, Radar, Admin CMS) shares the same crisp
/// Swiss directional motion with subtle outgoing-page parallax depth.
class SwissPageTransitionsBuilder extends PageTransitionsBuilder {
  const SwissPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (SwissMotion.reduceMotion(context)) {
      return child;
    }

    final CurvedAnimation primaryCurve = CurvedAnimation(
      parent: animation,
      curve: SwissMotion.curveEmphasized,
      reverseCurve: Curves.easeInCubic,
    );

    final CurvedAnimation secondaryCurve = CurvedAnimation(
      parent: secondaryAnimation,
      curve: SwissMotion.curveOut,
      reverseCurve: Curves.easeInCubic,
    );

    final Animation<Offset> inSlide = Tween<Offset>(
      begin: const Offset(0.055, 0.0),
      end: Offset.zero,
    ).animate(primaryCurve);

    final Animation<Offset> outParallax = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(-0.035, 0.0),
    ).animate(secondaryCurve);

    return SlideTransition(
      position: outParallax,
      child: FadeTransition(
        opacity: primaryCurve,
        child: SlideTransition(
          position: inSlide,
          child: child,
        ),
      ),
    );
  }
}

/// Crisp directional page route with selectable style (slideRight, slideUp, scaleFade).
/// Purpose (R-19): Preserves spatial continuity when drilling into Product Detail,
/// Cart, Checkout, Auth, Sell, or Order Confirmation screens.
class SwissPageRoute<T> extends PageRouteBuilder<T> {
  final WidgetBuilder builder;
  final SwissRouteStyle style;

  SwissPageRoute({
    required this.builder,
    this.style = SwissRouteStyle.slideRight,
    super.settings,
  }) : super(
          transitionDuration: SwissMotion.page,
          reverseTransitionDuration: SwissMotion.normal,
          pageBuilder: (context, animation, secondaryAnimation) =>
              builder(context),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            if (SwissMotion.reduceMotion(context)) {
              return child;
            }
            final CurvedAnimation curved = CurvedAnimation(
              parent: animation,
              curve: SwissMotion.curveEmphasized,
              reverseCurve: Curves.easeInCubic,
            );

            final CurvedAnimation secondaryCurved = CurvedAnimation(
              parent: secondaryAnimation,
              curve: SwissMotion.curveOut,
              reverseCurve: Curves.easeInCubic,
            );

            final Animation<Offset> outParallax = Tween<Offset>(
              begin: Offset.zero,
              end: const Offset(-0.03, 0.0),
            ).animate(secondaryCurved);

            Widget incoming;
            switch (style) {
              case SwissRouteStyle.slideUp:
                incoming = FadeTransition(
                  opacity: curved,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.0, 0.055),
                      end: Offset.zero,
                    ).animate(curved),
                    child: child,
                  ),
                );
                break;
              case SwissRouteStyle.scaleFade:
                incoming = FadeTransition(
                  opacity: curved,
                  child: ScaleTransition(
                    scale: Tween<double>(begin: 0.96, end: 1.0).animate(curved),
                    child: child,
                  ),
                );
                break;
              case SwissRouteStyle.slideRight:
                incoming = FadeTransition(
                  opacity: curved,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.055, 0.0),
                      end: Offset.zero,
                    ).animate(curved),
                    child: child,
                  ),
                );
                break;
            }

            return SlideTransition(
              position: outParallax,
              child: incoming,
            );
          },
        );
}

/// Tactile interactive card wrapper with desktop hover lift + subtle press detent.
/// Purpose (R-19, R-12): Communicates clickability of inventory cards via border
/// contrast and restrained elevation only on active interaction, keeping idle
/// cards flat on the Swiss paper grid.
class SwissInteractiveCard extends StatefulWidget {
  final Widget Function(BuildContext context, bool isHovered) builder;
  final BorderRadius borderRadius;
  final Color backgroundColor;
  final Color idleBorderColor;
  final Color hoverBorderColor;

  const SwissInteractiveCard({
    super.key,
    required this.builder,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
    this.backgroundColor = SwissColors.canvasPure,
    this.idleBorderColor = SwissColors.borderHairline,
    this.hoverBorderColor = SwissColors.controlBorder,
  });

  @override
  State<SwissInteractiveCard> createState() => _SwissInteractiveCardState();
}

class _SwissInteractiveCardState extends State<SwissInteractiveCard> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final bool reduce = SwissMotion.reduceMotion(context);
    final Duration animDuration = SwissMotion.duration(context, SwissMotion.fast);

    final double translateY = (!reduce && _hovered && !_pressed) ? -3.0 : 0.0;
    final double scale = (!reduce && _pressed) ? 0.988 : 1.0;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() {
        _hovered = false;
        _pressed = false;
      }),
      child: Listener(
        onPointerDown: (_) => setState(() => _pressed = true),
        onPointerUp: (_) => setState(() => _pressed = false),
        onPointerCancel: (_) => setState(() => _pressed = false),
        child: AnimatedContainer(
          duration: animDuration,
          curve: SwissMotion.curveOut,
          transform: Matrix4.identity()
            ..translateByDouble(0.0, translateY, 0.0, 1.0)
            ..scaleByDouble(scale, scale, 1.0, 1.0),
          transformAlignment: Alignment.center,
          decoration: BoxDecoration(
            color: widget.backgroundColor,
            borderRadius: widget.borderRadius,
            border: Border.all(
              color: _hovered
                  ? widget.hoverBorderColor
                  : widget.idleBorderColor,
            ),
            boxShadow: _hovered
                ? [
                    BoxShadow(
                      color: SwissColors.inkPrimary.withValues(alpha: 0.08),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : const [],
          ),
          clipBehavior: Clip.antiAlias,
          child: widget.builder(context, _hovered),
        ),
      ),
    );
  }
}

/// Subtle image scale zoom on card hover inside a clipped container.
/// Purpose (R-19, R-40): Signals photo inspection affordance without causing
/// any layout shift.
class SwissHoverImageZoom extends StatelessWidget {
  final bool isHovered;
  final Widget child;
  final double hoverScale;

  const SwissHoverImageZoom({
    super.key,
    required this.isHovered,
    required this.child,
    this.hoverScale = 1.045,
  });

  @override
  Widget build(BuildContext context) {
    final bool reduce = SwissMotion.reduceMotion(context);
    return AnimatedScale(
      scale: (!reduce && isHovered) ? hoverScale : 1.0,
      duration: SwissMotion.duration(context, SwissMotion.normal),
      curve: SwissMotion.curveOut,
      child: child,
    );
  }
}

/// Tactile press-scale wrapper for high-priority buttons (e.g., mobile "Jual").
/// Purpose (R-19): Provides physical detent feedback on tap without bounce noise.
class SwissPressScale extends StatefulWidget {
  final Widget child;
  final double pressedScale;

  const SwissPressScale({
    super.key,
    required this.child,
    this.pressedScale = 0.96,
  });

  @override
  State<SwissPressScale> createState() => _SwissPressScaleState();
}

class _SwissPressScaleState extends State<SwissPressScale> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final bool reduce = SwissMotion.reduceMotion(context);
    return Listener(
      onPointerDown: (_) => setState(() => _pressed = true),
      onPointerUp: (_) => setState(() => _pressed = false),
      onPointerCancel: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: (!reduce && _pressed) ? widget.pressedScale : 1.0,
        duration: SwissMotion.duration(context, SwissMotion.fast),
        curve: SwissMotion.curveOut,
        child: widget.child,
      ),
    );
  }
}

/// Animated Wishlist heart icon with one-shot confirmation pop.
/// Purpose (R-19): Confirms wishlist save/remove immediately at the point of tap.
class SwissAnimatedHeartIcon extends StatelessWidget {
  final bool isFavorite;
  final double size;
  final Color activeColor;
  final Color inactiveColor;

  const SwissAnimatedHeartIcon({
    super.key,
    required this.isFavorite,
    this.size = 18,
    this.activeColor = SwissColors.rauschCoral,
    this.inactiveColor = SwissColors.inkPrimary,
  });

  @override
  Widget build(BuildContext context) {
    final Duration duration = SwissMotion.duration(context, SwissMotion.normal);
    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: SwissMotion.curvePop,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, animation) {
        return ScaleTransition(
          scale: Tween<double>(begin: 0.72, end: 1.0).animate(animation),
          child: FadeTransition(opacity: animation, child: child),
        );
      },
      child: Icon(
        isFavorite ? Icons.favorite : Icons.favorite_border,
        key: ValueKey<bool>(isFavorite),
        size: size,
        color: isFavorite ? activeColor : inactiveColor,
      ),
    );
  }
}

/// Animated badge wrapper that pops subtly whenever the count increments.
/// Purpose (R-19): Draws brief attention to cart/order counter updates after an
/// add-to-cart or order action.
class SwissAnimatedBadge extends StatelessWidget {
  final int count;
  final Widget child;
  final Color backgroundColor;

  const SwissAnimatedBadge({
    super.key,
    required this.count,
    required this.child,
    this.backgroundColor = SwissColors.rauschCoral,
  });

  @override
  Widget build(BuildContext context) {
    final Duration duration = SwissMotion.duration(context, SwissMotion.normal);
    return Badge(
      isLabelVisible: count > 0,
      backgroundColor: backgroundColor,
      label: AnimatedSwitcher(
        duration: duration,
        switchInCurve: SwissMotion.curvePop,
        transitionBuilder: (labelChild, animation) {
          return ScaleTransition(
            scale: Tween<double>(begin: 0.65, end: 1.0).animate(animation),
            child: labelChild,
          );
        },
        child: Text(
          '$count',
          key: ValueKey<int>(count),
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
      child: child,
    );
  }
}

/// Smooth tabular-figure Rupiah number roll.
/// Purpose (R-19): Makes live total recalculations (COD Rp 0 vs Kurir Ongkir,
/// or cart item selection toggles) visually legible instead of a jarring snap.
class SwissAnimatedRupiah extends StatelessWidget {
  final int amount;
  final TextStyle style;
  final bool withPrefix;
  final int? maxLines;
  final TextOverflow? overflow;

  const SwissAnimatedRupiah({
    super.key,
    required this.amount,
    required this.style,
    this.withPrefix = true,
    this.maxLines,
    this.overflow,
  });

  @override
  Widget build(BuildContext context) {
    final Duration duration =
        SwissMotion.duration(context, SwissMotion.priceRoll);
    if (duration == Duration.zero) {
      return Text(
        SwissTheme.formatRupiah(amount, withPrefix: withPrefix),
        style: style,
        maxLines: maxLines,
        overflow: overflow,
      );
    }

    return TweenAnimationBuilder<int>(
      tween: IntTween(begin: amount, end: amount),
      duration: duration,
      curve: SwissMotion.curveOut,
      builder: (context, value, _) {
        return Text(
          SwissTheme.formatRupiah(value, withPrefix: withPrefix),
          style: style,
          maxLines: maxLines,
          overflow: overflow,
        );
      },
    );
  }
}

/// One-shot subtle entrance for grid items when filter/category results update.
/// Purpose (R-19): Guides the eye to newly filtered inventory items cleanly
/// with a capped stagger (max 180ms) so browsing stays fast.
class SwissStaggeredItem extends StatefulWidget {
  final int index;
  final Widget child;

  const SwissStaggeredItem({
    super.key,
    required this.index,
    required this.child,
  });

  @override
  State<SwissStaggeredItem> createState() => _SwissStaggeredItemState();
}

class _SwissStaggeredItemState extends State<SwissStaggeredItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    final int staggerMs = (widget.index * 32).clamp(0, 160);
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 220 + staggerMs),
    );

    final double startInterval =
        (staggerMs / (220 + staggerMs)).clamp(0.0, 0.45);
    final CurvedAnimation curve = CurvedAnimation(
      parent: _controller,
      curve: Interval(startInterval, 1.0, curve: SwissMotion.curveOut),
    );
    _opacity = curve;
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.04),
      end: Offset.zero,
    ).animate(curve);

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (SwissMotion.reduceMotion(context)) {
      return widget.child;
    }
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(
        position: _slide,
        child: widget.child,
      ),
    );
  }
}

/// Smooth directional crossfade + subtle slide for top-level tab/route switching.
/// Purpose (R-19): Eliminates abrupt screen flashes and follows the spatial order
/// of the nav bar when switching between Katalog, Radar COD, Pesanan, Akun, and Admin.
class SwissTabSwitcher extends StatelessWidget {
  final Object tabKey;
  final int direction;
  final Widget child;

  const SwissTabSwitcher({
    super.key,
    required this.tabKey,
    this.direction = 0,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final Duration duration = SwissMotion.duration(context, SwissMotion.normal);
    if (duration == Duration.zero) {
      return child;
    }

    final Offset beginOffset = direction == 0
        ? const Offset(0, 0.015)
        : Offset(direction > 0 ? 0.04 : -0.04, 0);

    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: SwissMotion.curveOut,
      switchOutCurve: Curves.easeIn,
      layoutBuilder: (currentChild, previousChildren) {
        return Stack(
          fit: StackFit.expand,
          children: [
            ...previousChildren,
            if (currentChild != null) currentChild,
          ],
        );
      },
      transitionBuilder: (innerChild, animation) {
        final bool isIncoming = innerChild.key == ValueKey<Object>(tabKey);
        final Offset slideStart =
            isIncoming ? beginOffset : Offset(-beginOffset.dx * 0.5, 0);
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: slideStart,
              end: Offset.zero,
            ).animate(animation),
            child: innerChild,
          ),
        );
      },
      child: KeyedSubtree(
        key: ValueKey<Object>(tabKey),
        child: child,
      ),
    );
  }
}

/// Smooth height + opacity reveal for conditional sections (e.g., Kos address
/// form in Checkout or bulk actions in Cart).
/// Purpose (R-19): Prevents jarring vertical jumps when toggling delivery options.
class SwissAnimatedExpand extends StatelessWidget {
  final bool show;
  final Widget child;

  const SwissAnimatedExpand({
    super.key,
    required this.show,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final Duration duration = SwissMotion.duration(context, SwissMotion.normal);
    return AnimatedSize(
      duration: duration,
      curve: SwissMotion.curveOut,
      alignment: Alignment.topCenter,
      child: show
          ? AnimatedOpacity(
              opacity: show ? 1.0 : 0.0,
              duration: duration,
              curve: SwissMotion.curveOut,
              child: child,
            )
          : const SizedBox.shrink(),
    );
  }
}

/// One-shot crisp scale + fade reveal for checkout confirmation banners/checkmarks.
/// Purpose (R-19): Gives clear visual closure when an order is successfully placed.
class SwissSuccessReveal extends StatelessWidget {
  final Widget child;

  const SwissSuccessReveal({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final Duration duration = SwissMotion.duration(context, SwissMotion.page);
    if (duration == Duration.zero) {
      return child;
    }

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: duration,
      curve: SwissMotion.curvePop,
      builder: (context, value, inner) {
        final double clampedOpacity = value.clamp(0.0, 1.0);
        final double scale = 0.94 + (0.06 * value);
        return Opacity(
          opacity: clampedOpacity,
          child: Transform.scale(
            scale: scale,
            child: inner,
          ),
        );
      },
      child: child,
    );
  }
}
