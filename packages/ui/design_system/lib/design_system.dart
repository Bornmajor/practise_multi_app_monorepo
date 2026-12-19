/// UI · design_system
///
/// SHARED by every app: spacing, radius, typography, widgets, theme building.
/// DIFFERENT per app:   colours only – each app passes its own [AppColors].
///
/// The design system never knows which apps exist; it only defines the SHAPE
/// of a palette (AppColors). The actual palettes live inside each app.
library;

export 'src/app_theme.dart';
export 'src/tokens/app_colors.dart';
export 'src/tokens/app_radius.dart';
export 'src/tokens/app_spacing.dart';
export 'src/widgets/app_async_view.dart';
export 'src/widgets/app_primary_button.dart';
export 'src/widgets/app_section_card.dart';
