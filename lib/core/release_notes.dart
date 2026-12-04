/// One entry on the "What's new" page.
class ReleaseNote {
  const ReleaseNote({
    required this.version,
    required this.date,
    required this.title,
    required this.highlights,
  });

  final String version;

  /// Month and year, e.g. "October 2026".
  final String date;
  final String title;

  /// What changed, in the words a user would use.
  final List<String> highlights;
}

/// Every release, newest first. Add an entry with each version bump.
const List<ReleaseNote> kReleaseNotes = [
  ReleaseNote(
    version: '2.1.0',
    date: 'December 2026',
    title: 'Order invoices with GST',
    highlights: [
      'Every order has an Invoice button, in the orders list and on the order '
          'page. It opens a preview where you can review the invoice, then '
          'Save as PDF or Print.',
      'The invoice fills itself in from the order: business name, address '
          'and GSTIN, order number, date, customer, product and amounts.',
      'Orders have a GST % field. The selling cost you enter includes GST, '
          'and the price without GST is worked out and saved with the order.',
      'The invoice shows the price without GST, the GST amount and the '
          'total, plus any shipping, other charges and discount.',
      'Business settings now have Business Address, GSTIN, Contact Email and '
          'Contact Phone, which are printed on invoices.',
      'Products have a Type: Product (E-commerce) or IT Service. Each invoice '
          'prints simple terms and notes that match its type.',
    ],
  ),
  ReleaseNote(
    version: '2.0.0',
    date: 'October 2026',
    title: 'On-device AI: forecasts, unusual-spend checks and smarter forms',
    highlights: [
      'The dashboard now forecasts the next 3 months of revenue and net '
          'profit from your own history, with a likely range, the method used '
          'and how close past forecasts came.',
      'The revenue and profit trend shows that range as a shaded band, and '
          'the headline projection shows where this period is likely to end.',
      'Goals use the same forecast to show where each revenue or profit goal '
          'is heading.',
      'Forecasts appear once a business has 6 months of history and stay '
          'hidden when the history is too erratic to trust.',
      'With enough history, a small AI model runs on your own device to '
          'sharpen forecasts and spot unusual spending. It is used only when it '
          'beats the built-in methods.',
      'Expense category and campaign platform suggestions learn from your own '
          'records once there are enough of them.',
      'Nothing is sent anywhere: the AI runs in your browser and costs no '
          'database reads or writes. What it learns is cleared when you sign '
          'out, unless an admin changes that.',
      'Switch on-device AI off for yourself, or clear what it learned, in '
          'Settings > On-device AI. Admins can see its status in Settings > '
          'Smart AI.',
    ],
  ),
  ReleaseNote(
    version: '1.5.0',
    date: 'October 2026',
    title: 'Make it yours: organisation settings, and goals',
    highlights: [
      'Settings is redesigned and open to everyone. Search it, or browse '
          'Personal, Organisation and System sections.',
      'Personal settings: choose light, dark or system appearance, reduce '
          'motion, pick a density, and hide alert types you don\'t need.',
      'Owners and admins can now customise the app for everyone: name, '
          'tagline, logo and brand colour (with a live light and dark '
          'preview), corners, chart colours, density and motion.',
      'Switch off sections and features you don\'t use. Hidden sections '
          'disappear from menus, but every total still includes their data.',
      'Choose where people land after signing in and which sections sit in '
          'the phone\'s bottom bar.',
      'Set organisation defaults: currency for new businesses, date and '
          'number formats, the dashboard\'s period and comparison, the '
          'financial year\'s start month, the new-order status, rows per '
          'table page and how often data refreshes.',
      'Rearrange or hide dashboard sections and pick its four headline '
          'figures. Tables can use zebra stripes, a fixed header and default '
          'columns for everyone.',
      'Tune alerts: switch types off and set the windows and thresholds '
          'that raise them.',
      'New Goals page: set monthly, quarterly or yearly targets for revenue, '
          'profit, orders or units. Progress rings show where you are, '
          'whether you are on pace, where you are heading and what you need '
          'each day.',
      'Plan a whole year at once: split a yearly target evenly or in line '
          'with last year, and copy targets forward month to month.',
      'Goals appear on the dashboard, and the alerts center warns you when '
          'one is at risk or falling behind.',
    ],
  ),
  ReleaseNote(
    version: '1.4.0',
    date: 'October 2026',
    title: 'Every page redesigned: smarter tables, easier forms',
    highlights: [
      'Every list and record page has a new look. Lists open with headline '
          'figures for what you are looking at, and record pages put the key '
          'numbers, status and actions right at the top.',
      'Tables are far more powerful: one-tap status filters, filters on any '
          'column, sorting, choosing and reordering columns, and saved views. '
          'Totals at the bottom follow your filters.',
      'Select several rows to change their status or delete them in one go.',
      'Export downloads exactly what you see: your search, filters and '
          'columns.',
      'On a phone, tables turn into easy-to-read cards.',
      'Forms open in a side panel (full screen on a phone) and are split into '
          'clear sections you can jump between. If a save fails, the form lists '
          'the fields that need attention.',
      'Forms keep an unsaved draft of new records. Close by accident and you '
          'will be offered your draft next time.',
      'Amounts use your business\'s currency and are grouped as you type '
          '(1,25,000). Date fields have Today and Clear buttons.',
      'Press Ctrl+Enter (⌘+Enter on Mac) to save a form, and Esc to close it.',
      'Duplicate an order to record a similar one in seconds. The order form '
          'shows revenue, cost and profit as you type.',
      'Forms suggest values from your own records, such as a product\'s last '
          'and typical price. Nothing is filled in until you tap a '
          'suggestion.',
      'Archived and inactive businesses can be restored from the list or '
          'the business page.',
    ],
  ),
  ReleaseNote(
    version: '1.3.0',
    date: 'October 2026',
    title: 'A new dashboard, and an alerts center',
    highlights: [
      'The dashboard is completely redesigned. It opens with a greeting, your '
          'four headline figures and how they changed, each with a 12-month '
          'trend line.',
      'Compare with the previous period or the same period last year. While '
          'a period is still running, both sides stop at today.',
      'See where the period is heading at your current pace, on the new '
          'Revenue & Profit Trend chart.',
      'New charts: a profit waterfall from revenue to net profit, spend by '
          'platform, return on ad spend by campaign, order status, and a '
          'side-by-side comparison of your businesses.',
      'Attention & insights picks out what changed: big moves in revenue or '
          'margin, one product carrying the sales, campaigns not paying back, '
          'and unusual spend.',
      'Tap any figure to open its report. Rows in the dashboard tables open '
          'the record, and search now finds every row, not just the top ten.',
      'Every chart can be viewed as a table.',
      'The new alerts center lists contracts expiring or overdue, campaigns '
          'ending, products with thin margins and unusual spend. Snooze or '
          'dismiss alerts; the bell shows how many need you.',
      'Works on any screen: on a phone the dashboard rearranges itself and '
          'the tables become simple lists.',
    ],
  ),
  ReleaseNote(
    version: '1.2.0',
    date: 'October 2026',
    title: 'New navigation, dark mode and quick search',
    highlights: [
      'A dark theme. Switch between Light, Dark and System from your profile '
          'menu.',
      'New navigation: sections are grouped in the sidebar, which you can '
          'collapse. Tablets get an icon rail, and phones a bottom bar.',
      'Pin any page to the sidebar for one-click access.',
      'Press Ctrl+K (⌘K on Mac) to search everything or jump anywhere. Press ? '
          'to see all keyboard shortcuts.',
      'Each section remembers where you were, and your business and period '
          'selection is kept when you come back.',
      'Press Ctrl+Enter in any form to save.',
      'Sign-in remembers your username and warns you when Caps Lock is on.',
      'Prefer fewer animations? Press Ctrl+K and choose Reduce motion. Your '
          "device's reduce-motion setting is respected too.",
    ],
  ),
  ReleaseNote(
    version: '1.1.0',
    date: 'October 2026',
    title: 'Faster, and saves are instant',
    highlights: [
      'Saving, editing and deleting update the screen straight away, without '
          'reloading everything.',
      'The app opens faster: your last data shows at once while the latest '
          'loads in the background.',
      'The top bar shows when your data last synced. Use Sync now to pick up '
          "other people's changes.",
      'Signing in with your login ID works for everyone. You can also sign in '
          'with your email address.',
      'Campaigns have a Type field, and expenses a Description field.',
      "Opening a page you don't have access to shows a clear message.",
      'New versions reach you straight away, instead of an old copy staying '
          'cached in your browser.',
    ],
  ),
  ReleaseNote(
    version: '1.0.0',
    date: 'Initial release',
    title: 'Business Manager',
    highlights: [
      'Dashboard with profit scorecards, charts and tables.',
      'Businesses, products, campaigns, orders, expenses, dealers and '
          'customers.',
      'Reports with CSV export, and invoices for customers.',
      'Users with roles and per-person permissions.',
    ],
  ),
];
