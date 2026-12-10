import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': _enUS,
    'fil': _fil,
    'zh': _zhCN,
    'ja': _ja,
    'ko': _ko,
  };

  String translate(String key) {
    final languageCode = locale.languageCode;
    return _localizedValues[languageCode]?[key] ?? _localizedValues['en']![key] ?? key;
  }

  // Helper method for easy access
  String get(String key) => translate(key);

  // Supported locales
  static const List<Locale> supportedLocales = [
    Locale('en', ''),
    Locale('fil', ''),
    Locale('zh', ''),
    Locale('ja', ''),
    Locale('ko', ''),
  ];
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'fil', 'zh', 'ja', 'ko'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

// English translations
const Map<String, String> _enUS = {
  // Welcome Screen
  'welcome_to': 'WELCOME TO',
  'app_name': 'Stash',
  'welcome_description': 'Track expenses, manage wallets,\nand take control of your finances.',
  'get_started': 'Get Started',
  'sign_in': 'Sign In',
  'or_continue_with': 'or continue with',
  'google': 'Google',
  'facebook': 'Facebook',
  
  // Sign In Screen
  'welcome_back': 'Welcome Back',
  'sign_in_to_continue': 'Sign in to continue',
  'email': 'Email',
  'password': 'Password',
  'forgot_password': 'Forgot Password?',
  'dont_have_account': 'Don\'t have an account? ',
  'sign_up': 'Sign Up',
  'enter_your_email': 'Enter your email',
  'enter_your_password': 'Enter your password',
  'please_enter_email': 'Please enter your email',
  'please_enter_valid_email': 'Please enter a valid email',
  'please_enter_password': 'Please enter your password',
  'invalid_credentials': 'Invalid email or password',
  'login_failed': 'Login failed. Please try again.',
  
  // Sign Up Screen
  'create_account': 'Create Account',
  'sign_up_description': 'Create an account to get started',
  'full_name': 'Full Name',
  'confirm_password': 'Confirm Password',
  'already_have_account': 'Already have an account? ',
  'enter_your_name': 'Enter your full name',
  'confirm_your_password': 'Confirm your password',
  'please_enter_name': 'Please enter your name',
  'password_min_length': 'Password must be at least 6 characters',
  'passwords_dont_match': 'Passwords don\'t match',
  
  // Email Verification
  'verify_email': 'Verify Your Email',
  'verification_code_sent': 'We\'ve sent a verification code to',
  'enter_code': 'Enter the 6-digit code',
  'verify': 'Verify',
  'didnt_receive_code': 'Didn\'t receive the code? ',
  'resend': 'Resend',
  'invalid_code': 'Invalid verification code',
  'verification_success': 'Email verified successfully!',
  
  // Account Created
  'account_created': 'Account Created!',
  'account_created_message': 'Your account has been created successfully. You can now start managing your finances.',
  'continue': 'Continue',
  
  // Two Factor Authentication
  'two_factor_auth': 'Two-Factor Authentication',
  'enter_2fa_code': 'Enter the 6-digit code sent to your email',
  'invalid_2fa_code': 'Invalid authentication code',
  
  // Home Screen
  'total_balance': 'Total Balance',
  'wallets': 'Wallets',
  'monthly_budget': 'Monthly Budget',
  'spent': 'Spent',
  'of': 'of',
  'quick_actions': 'Quick Actions',
  'income': 'Income',
  'expense': 'Expense',
  'transfer': 'Transfer',
  'recent_transactions': 'Recent Transactions',
  'see_all': 'See All',
  'no_transactions': 'No transactions yet',
  'add_wallet': 'Add Wallet',
  
  // Wallets Screen
  'my_wallets': 'My Wallets',
  'wallet_type': 'Wallet Type',
  'balance': 'Balance',
  'delete_wallet': 'Delete Wallet',
  'edit_wallet': 'Edit Wallet',
  'wallet_name': 'Wallet Name',
  'wallet_description': 'Description',
  'save': 'Save',
  'cancel': 'Cancel',
  'delete': 'Delete',
  'delete_wallet_confirm': 'Are you sure you want to delete this wallet?',
  'delete_wallet_warning': 'This action cannot be undone.',
  
  // Transactions Screen
  'transactions': 'Transactions',
  'all': 'All',
  'today': 'Today',
  'this_week': 'This Week',
  'this_month': 'This Month',
  'filter': 'Filter',
  'category': 'Category',
  'amount': 'Amount',
  'date': 'Date',
  'description': 'Description',
  
  // Budgets Screen
  'budgets': 'Budgets',
  'add_budget': 'Add Budget',
  'budget_limit': 'Budget Limit',
  'period': 'Period',
  'monthly': 'Monthly',
  'weekly': 'Weekly',
  'daily': 'Daily',
  'edit_budget': 'Edit Budget',
  'delete_budget': 'Delete Budget',
  'delete_budget_confirm': 'Are you sure you want to delete this budget?',
  
  // Analytics Screen
  'analytics': 'Analytics',
  'spending_overview': 'Spending Overview',
  'income_vs_expenses': 'Income vs Expenses',
  'top_categories': 'Top Categories',
  'monthly_trend': 'Monthly Trend',
  
  // Settings Screen
  'settings': 'Settings',
  'account': 'ACCOUNT',
  'personal_information': 'Personal Information',
  'personal_info_subtitle': 'Name, Date of Birth',
  'security': 'Security',
  'security_subtitle': 'Password, Biometric',
  'customise': 'CUSTOMISE',
  'notification': 'Notification',
  'notification_subtitle': 'Alerts, Alarms and memos',
  'preferences': 'Preferences',
  'preferences_subtitle': 'Currency and Language',
  'data': 'DATA',
  'data_storage': 'Data & Storage',
  'data_storage_subtitle': 'File and cache (00)',
  'more': 'MORE',
  'about_stash': 'About Stash',
  'sign_out': 'Sign Out',
  'sign_out_confirm': 'Are you sure you want to sign out?',
  
  // Personal Info Screen
  'phone_number': 'Phone Number',
  'about': 'About',
  'save_changes': 'Save Changes',
  'changes_saved': 'Changes saved successfully',
  
  // Security Screen
  'change_password': 'Change Password',
  'two_factor_authentication': 'Two-Factor Authentication',
  '2fa_subtitle': 'Extra layer for your data',
  'login_alerts': 'Login Alerts',
  'login_alerts_subtitle': 'Get notified when someone logs in',
  'current_password': 'Current Password',
  'new_password': 'New Password',
  'confirm_new_password': 'Confirm New Password',
  'password_changed': 'Password changed successfully',
  'incorrect_password': 'Incorrect current password',
  
  // Preferences Screen
  'customize_preferences': 'Customize your preferences',
  'appearance': 'APPEARANCE',
  'dark_mode': 'Dark Mode',
  'dark_mode_subtitle': 'System default',
  'compact_view': 'Compact View',
  'compact_view_subtitle': 'Most recent data are on top',
  'regional': 'REGIONAL',
  'currency': 'Currency',
  'language': 'Language',
  'in_budget': 'IN-BUDGET',
  'show_cards': 'Show Cards',
  'show_cards_subtitle': 'Get like you\'re part of your card',
  'dark_mode_enabled': 'Dark mode enabled',
  'dark_mode_disabled': 'Dark mode disabled',
  'currency_changed': 'Currency changed to',
  'language_changed': 'Language changed to',
  'select_currency': 'Select Currency',
  'select_language': 'Select Language',
  'currency_locked_title': 'Currency Not Available',
  'currency_locked_message': 'Only Philippine Pesos (PHP) is available at the moment. More currencies coming soon!',
  'ok': 'OK',
  
  // Notification Screen
  'transaction_alerts': 'Transaction Alerts',
  'transaction_alerts_subtitle': 'Notify when transaction occurs',
  'budget_warnings': 'Budget Warnings',
  'budget_warnings_subtitle': 'Alert when budget limit is reached',
  'weekly_reports': 'Weekly Reports',
  'weekly_reports_subtitle': 'Get weekly spending reports',
  'notifications': 'Notifications',
  
  // Data Storage Screen
  'clear_cache': 'Clear Cache',
  'clear_cache_subtitle': 'Remove temporary files',
  'export_data': 'Export Data',
  'export_data_subtitle': 'Download your financial data',
  'delete_account': 'Delete Account',
  'delete_account_subtitle': 'Permanently delete your account',
  
  // Categories
  'food': 'Food',
  'transportation': 'Transportation',
  'shopping': 'Shopping',
  'entertainment': 'Entertainment',
  'bills': 'Bills',
  'health': 'Health',
  'education': 'Education',
  'other': 'Other',
  'salary': 'Salary',
  'freelance': 'Freelance',
  'investment': 'Investment',
  'gift': 'Gift',
  
  // Wallet Types
  'cash': 'Cash',
  'bank_account': 'Bank Account',
  'credit_card': 'Credit Card',
  'e_wallet': 'E-Wallet',
  
  // Common
  'add': 'Add',
  'edit': 'Edit',
  'done': 'Done',
  'close': 'Close',
  'confirm': 'Confirm',
  'yes': 'Yes',
  'no': 'No',
  'search': 'Search',
  'loading': 'Loading...',
  'error': 'Error',
  'success': 'Success',
  'warning': 'Warning',
  'left': 'left',
  'wallet': 'wallet',
  'budget': 'budget',
  'yesterday': 'Yesterday',
  'earlier': 'Earlier',
  'home': 'Home',
  
  // Quick Add Popup
  'quick_add': 'Quick Add',
  'select_category': 'Select category',
  'select_wallet': 'Select Wallet',
  'select_destination_wallet': 'Select destination wallet',
  'from_wallet': 'From Wallet',
  'to_wallet': 'To Wallet',
  'please_fill_all_fields': 'Please fill in all fields',
  'insufficient_balance': 'Insufficient balance',
  'enter_amount': 'Enter amount',
  'enter_description': 'Enter description',
  'no_wallets_available': 'No Wallets Available',
  'create_wallet_first': 'Please create a wallet first before adding transactions.',
  'go_to_wallets': 'Go to Wallets',
  'please_enter_amount': 'Please enter an amount',
  'please_select_category': 'Please select a category',
  'please_select_wallet': 'Please select a wallet',
  'please_select_destination': 'Please select destination wallet',
  'please_enter_valid_amount': 'Please enter a valid amount',
  'income_added': 'Income added successfully!',
  'expense_added': 'Expense added successfully!',
  'transfer_completed': 'Transfer completed successfully!',
  
  // Home Screen  
  'good_day': 'Good Day!',
  'this_month_in': 'This Month In',
  'this_month_out': 'This Month Out',
  'main_wallet': 'Main Wallet',
  'default_wallet': 'Default wallet',
  'wallets_total': 'wallets total',
  'used': 'used',
  'add_income': 'Add Income',
  'add_expense': 'Add Expense',
  'add_first_transaction': 'Add your first transaction to get started',
  
  // Wallets Screen
  'monthly_spending': 'Monthly Spending',
  'current_balance': 'Current Balance',
  
  // Budgets Screen
  'no_budgets_yet': 'No budgets yet',
  'start_creating_budgets': 'Start creating budgets to track your spending',
  'budget_limit_exceeds': 'Budget limit exceeds total balance',
  
  // Transactions Screen
  'add_transaction': 'Add Transaction',
  'search_transactions': 'Search transactions',
  'no_transactions_found': 'No transactions found',
  'all_wallets': 'All Wallets',
  
  // Analytics Screen
  'net_savings': 'Net Savings',
  'daily_average': 'Daily Average',
  'total_income': 'Total Income',
  'total_expenses': 'Total Expenses',
  'week': 'WEEK',
  'month': 'MONTH',
  'year': 'YEAR',
  'no_data_available': 'No data available',
  'start_adding_transactions': 'Start adding transactions to see analytics',
};

// Filipino translations
const Map<String, String> _fil = {
  // Welcome Screen
  'welcome_to': 'MALIGAYANG PAGDATING SA',
  'app_name': 'Stash',
  'welcome_description': 'Subaybayan ang mga gastos, pamahalaan ang mga wallet,\nat kontrolin ang iyong pananalapi.',
  'get_started': 'Magsimula',
  'sign_in': 'Mag-sign In',
  'or_continue_with': 'o magpatuloy gamit ang',
  'google': 'Google',
  'facebook': 'Facebook',
  
  // Sign In Screen
  'welcome_back': 'Maligayang Pagbabalik',
  'sign_in_to_continue': 'Mag-sign in upang magpatuloy',
  'email': 'Email',
  'password': 'Password',
  'forgot_password': 'Nakalimutan ang Password?',
  'dont_have_account': 'Walang account? ',
  'sign_up': 'Mag-sign Up',
  'enter_your_email': 'Ilagay ang iyong email',
  'enter_your_password': 'Ilagay ang iyong password',
  'please_enter_email': 'Mangyaring ilagay ang iyong email',
  'please_enter_valid_email': 'Mangyaring maglagay ng wastong email',
  'please_enter_password': 'Mangyaring ilagay ang iyong password',
  'invalid_credentials': 'Maling email o password',
  'login_failed': 'Nabigo ang pag-login. Pakisubukan muli.',
  
  // Sign Up Screen
  'create_account': 'Lumikha ng Account',
  'sign_up_description': 'Gumawa ng account upang magsimula',
  'full_name': 'Buong Pangalan',
  'confirm_password': 'Kumpirmahin ang Password',
  'already_have_account': 'Mayroon nang account? ',
  'enter_your_name': 'Ilagay ang iyong buong pangalan',
  'confirm_your_password': 'Kumpirmahin ang iyong password',
  'please_enter_name': 'Mangyaring ilagay ang iyong pangalan',
  'password_min_length': 'Ang password ay dapat na hindi bababa sa 6 na character',
  'passwords_dont_match': 'Hindi tugma ang mga password',
  
  // Email Verification
  'verify_email': 'I-verify ang Iyong Email',
  'verification_code_sent': 'Nagpadala kami ng verification code sa',
  'enter_code': 'Ilagay ang 6-digit na code',
  'verify': 'I-verify',
  'didnt_receive_code': 'Hindi natanggap ang code? ',
  'resend': 'Ipadala Muli',
  'invalid_code': 'Maling verification code',
  'verification_success': 'Matagumpay na na-verify ang email!',
  
  // Account Created
  'account_created': 'Nagawa ang Account!',
  'account_created_message': 'Matagumpay na nagawa ang iyong account. Maaari ka nang magsimulang pamahalaan ang iyong pananalapi.',
  'continue': 'Magpatuloy',
  
  // Two Factor Authentication
  'two_factor_auth': 'Two-Factor Authentication',
  'enter_2fa_code': 'Ilagay ang 6-digit na code na ipinadala sa iyong email',
  'invalid_2fa_code': 'Maling authentication code',
  
  // Home Screen
  'total_balance': 'Kabuuang Balanse',
  'wallets': 'Mga Wallet',
  'monthly_budget': 'Buwanang Badyet',
  'spent': 'Ginastos',
  'of': 'ng',
  'quick_actions': 'Mabilisang Aksyon',
  'income': 'Kita',
  'expense': 'Gastos',
  'transfer': 'Paglipat',
  'recent_transactions': 'Kamakailang Transaksyon',
  'see_all': 'Tingnan Lahat',
  'no_transactions': 'Walang transaksyon pa',
  'add_wallet': 'Magdagdag ng Wallet',
  
  // Wallets Screen
  'my_wallets': 'Aking Mga Wallet',
  'wallet_type': 'Uri ng Wallet',
  'balance': 'Balanse',
  'delete_wallet': 'Tanggalin ang Wallet',
  'edit_wallet': 'I-edit ang Wallet',
  'wallet_name': 'Pangalan ng Wallet',
  'wallet_description': 'Paglalarawan',
  'save': 'I-save',
  'cancel': 'Kanselahin',
  'delete': 'Tanggalin',
  'delete_wallet_confirm': 'Sigurado ka bang gusto mong tanggalin ang wallet na ito?',
  'delete_wallet_warning': 'Hindi maaaring bawiin ang aksyong ito.',
  
  // Transactions Screen
  'transactions': 'Mga Transaksyon',
  'all': 'Lahat',
  'today': 'Ngayong Araw',
  'this_week': 'Ngayong Linggo',
  'this_month': 'Ngayong Buwan',
  'filter': 'Salain',
  'category': 'Kategorya',
  'amount': 'Halaga',
  'date': 'Petsa',
  'description': 'Paglalarawan',
  
  // Budgets Screen
  'budgets': 'Mga Badyet',
  'add_budget': 'Magdagdag ng Badyet',
  'budget_limit': 'Limitasyon ng Badyet',
  'period': 'Panahon',
  'monthly': 'Buwanang',
  'weekly': 'Lingguhang',
  'daily': 'Araw-araw',
  'edit_budget': 'I-edit ang Badyet',
  'delete_budget': 'Tanggalin ang Badyet',
  'delete_budget_confirm': 'Sigurado ka bang gusto mong tanggalin ang badyet na ito?',
  
  // Analytics Screen
  'analytics': 'Analytics',
  'spending_overview': 'Pangkalahatang Gastos',
  'income_vs_expenses': 'Kita vs Gastos',
  'top_categories': 'Nangungunang Kategorya',
  'monthly_trend': 'Buwanang Uso',
  
  // Settings Screen
  'settings': 'Mga Setting',
  'account': 'ACCOUNT',
  'personal_information': 'Personal na Impormasyon',
  'personal_info_subtitle': 'Pangalan, Petsa ng Kapanganakan',
  'security': 'Seguridad',
  'security_subtitle': 'Password, Biometric',
  'customise': 'IPASADYA',
  'notification': 'Notipikasyon',
  'notification_subtitle': 'Mga alerto, alarma at memo',
  'preferences': 'Mga Kagustuhan',
  'preferences_subtitle': 'Pera at Wika',
  'data': 'DATA',
  'data_storage': 'Data at Storage',
  'data_storage_subtitle': 'File at cache (00)',
  'more': 'IBA PA',
  'about_stash': 'Tungkol sa Stash',
  'sign_out': 'Mag-sign Out',
  'sign_out_confirm': 'Sigurado ka bang gusto mong mag-sign out?',
  
  // Personal Info Screen
  'phone_number': 'Numero ng Telepono',
  'about': 'Tungkol',
  'save_changes': 'I-save ang mga Pagbabago',
  'changes_saved': 'Matagumpay na na-save ang mga pagbabago',
  
  // Security Screen
  'change_password': 'Baguhin ang Password',
  'two_factor_authentication': 'Two-Factor Authentication',
  '2fa_subtitle': 'Karagdagang layer para sa iyong data',
  'login_alerts': 'Mga Alerto sa Pag-login',
  'login_alerts_subtitle': 'Makatanggap ng abiso kapag may nag-login',
  'current_password': 'Kasalukuyang Password',
  'new_password': 'Bagong Password',
  'confirm_new_password': 'Kumpirmahin ang Bagong Password',
  'password_changed': 'Matagumpay na nabago ang password',
  'incorrect_password': 'Maling kasalukuyang password',
  
  // Preferences Screen
  'customize_preferences': 'Ipasadya ang iyong mga kagustuhan',
  'appearance': 'HITSURA',
  'dark_mode': 'Dark Mode',
  'dark_mode_subtitle': 'Default ng sistema',
  'compact_view': 'Compact View',
  'compact_view_subtitle': 'Pinakabagong data ay nasa itaas',
  'regional': 'REHIYONAL',
  'currency': 'Pera',
  'language': 'Wika',
  'in_budget': 'SA-BADYET',
  'show_cards': 'Ipakita ang mga Card',
  'show_cards_subtitle': 'Maging bahagi ng iyong card',
  'dark_mode_enabled': 'Na-enable ang dark mode',
  'dark_mode_disabled': 'Na-disable ang dark mode',
  'currency_changed': 'Nabago ang pera sa',
  'language_changed': 'Nabago ang wika sa',
  'select_currency': 'Pumili ng Pera',
  'select_language': 'Pumili ng Wika',
  'currency_locked_title': 'Hindi Available ang Pera',
  'currency_locked_message': 'Tanging Philippine Pesos (PHP) lamang ang available sa ngayon. Mas maraming pera ay darating na!',
  'ok': 'OK',
  
  // Notification Screen
  'transaction_alerts': 'Mga Alerto sa Transaksyon',
  'transaction_alerts_subtitle': 'Mag-abiso kapag may transaksyon',
  'budget_warnings': 'Mga Babala sa Badyet',
  'budget_warnings_subtitle': 'Mag-alerto kapag naabot na ang limitasyon',
  'weekly_reports': 'Lingguhang Ulat',
  'weekly_reports_subtitle': 'Makatanggap ng lingguhang ulat ng gastos',
  'notifications': 'Mga Notipikasyon',
  
  // Data Storage Screen
  'clear_cache': 'I-clear ang Cache',
  'clear_cache_subtitle': 'Tanggalin ang pansamantalang mga file',
  'export_data': 'I-export ang Data',
  'export_data_subtitle': 'I-download ang iyong financial data',
  'delete_account': 'Tanggalin ang Account',
  'delete_account_subtitle': 'Permanenteng tanggalin ang iyong account',
  
  // Categories
  'food': 'Pagkain',
  'transportation': 'Transportasyon',
  'shopping': 'Pamimili',
  'entertainment': 'Libangan',
  'bills': 'Mga Bayarin',
  'health': 'Kalusugan',
  'education': 'Edukasyon',
  'other': 'Iba Pa',
  'salary': 'Sahod',
  'freelance': 'Freelance',
  'investment': 'Pamumuhunan',
  'gift': 'Regalo',
  
  // Wallet Types
  'cash': 'Cash',
  'bank_account': 'Bank Account',
  'credit_card': 'Credit Card',
  'e_wallet': 'E-Wallet',
  
  // Common
  'add': 'Magdagdag',
  'edit': 'I-edit',
  'done': 'Tapos',
  'close': 'Isara',
  'confirm': 'Kumpirmahin',
  'yes': 'Oo',
  'no': 'Hindi',
  'search': 'Maghanap',
  'loading': 'Naglo-load...',
  'error': 'Error',
  'success': 'Tagumpay',
  'warning': 'Babala',
  'left': 'natitira',
  'wallet': 'wallet',
  'budget': 'badyet',
  'yesterday': 'Kahapon',
  'earlier': 'Mas Maaga',
  'home': 'Home',
  
  // Quick Add Popup
  'quick_add': 'Mabilis na Pagdagdag',
  'select_category': 'Pumili ng kategorya',
  'select_wallet': 'Pumili ng Wallet',
  'select_destination_wallet': 'Pumili ng destination wallet',
  'from_wallet': 'Mula sa Wallet',
  'to_wallet': 'Papunta sa Wallet',
  'please_fill_all_fields': 'Mangyaring punan ang lahat ng field',
  'insufficient_balance': 'Kulang ang balanse',
  'enter_amount': 'Ilagay ang halaga',
  'enter_description': 'Ilagay ang paglalarawan',
  'no_wallets_available': 'Walang Available na Wallet',
  'create_wallet_first': 'Mangyaring gumawa muna ng wallet bago magdagdag ng transaksyon.',
  'go_to_wallets': 'Pumunta sa Wallets',
  'please_enter_amount': 'Mangyaring maglagay ng halaga',
  'please_select_category': 'Mangyaring pumili ng kategorya',
  'please_select_wallet': 'Mangyaring pumili ng wallet',
  'please_select_destination': 'Mangyaring pumili ng destination wallet',
  'please_enter_valid_amount': 'Mangyaring maglagay ng wastong halaga',
  'income_added': 'Matagumpay na naidagdag ang kita!',
  'expense_added': 'Matagumpay na naidagdag ang gastos!',
  'transfer_completed': 'Matagumpay na nakumpleto ang paglipat!',
  
  // Home Screen
  'good_day': 'Magandang Araw!',
  'this_month_in': 'Kita ng Buwang Ito',
  'this_month_out': 'Gastos ng Buwang Ito',
  'main_wallet': 'Pangunahing Wallet',
  'default_wallet': 'Default na wallet',
  'wallets_total': 'kabuuang wallet',
  'used': 'ginamit',
  'add_income': 'Magdagdag ng Kita',
  'add_expense': 'Magdagdag ng Gastos',
  'add_first_transaction': 'Magdagdag ng unang transaksyon upang magsimula',
  
  // Wallets Screen
  'monthly_spending': 'Buwanang Gastos',
  'current_balance': 'Kasalukuyang Balanse',
  
  // Budgets Screen
  'no_budgets_yet': 'Walang badyet pa',
  'start_creating_budgets': 'Magsimulang lumikha ng mga badyet upang subaybayan ang iyong gastos',
  'budget_limit_exceeds': 'Ang limitasyon ng badyet ay lumampas sa kabuuang balanse',
  
  // Transactions Screen
  'add_transaction': 'Magdagdag ng Transaksyon',
  'search_transactions': 'Maghanap ng mga transaksyon',
  'no_transactions_found': 'Walang nahanap na transaksyon',
  'all_wallets': 'Lahat ng Wallet',
  
  // Analytics Screen
  'net_savings': 'Netong Ipon',
  'daily_average': 'Araw-araw na Average',
  'total_income': 'Kabuuang Kita',
  'total_expenses': 'Kabuuang Gastos',
  'week': 'LINGGO',
  'month': 'BUWAN',
  'year': 'TAON',
  'no_data_available': 'Walang available na data',
  'start_adding_transactions': 'Magsimulang magdagdag ng mga transaksyon upang makita ang analytics',
};

// Simplified Chinese translations
const Map<String, String> _zhCN = {
  // Welcome Screen
  'welcome_to': '欢迎使用',
  'app_name': 'Stash',
  'welcome_description': '跟踪支出，管理钱包，\n掌控您的财务。',
  'get_started': '开始使用',
  'sign_in': '登录',
  'or_continue_with': '或继续使用',
  'google': 'Google',
  'facebook': 'Facebook',
  
  // Sign In Screen
  'welcome_back': '欢迎回来',
  'sign_in_to_continue': '登录以继续',
  'email': '电子邮件',
  'password': '密码',
  'forgot_password': '忘记密码？',
  'dont_have_account': '还没有账户？',
  'sign_up': '注册',
  'enter_your_email': '输入您的电子邮件',
  'enter_your_password': '输入您的密码',
  'please_enter_email': '请输入您的电子邮件',
  'please_enter_valid_email': '请输入有效的电子邮件',
  'please_enter_password': '请输入您的密码',
  'invalid_credentials': '电子邮件或密码无效',
  'login_failed': '登录失败。请重试。',
  
  // Sign Up Screen
  'create_account': '创建账户',
  'sign_up_description': '创建账户以开始使用',
  'full_name': '全名',
  'confirm_password': '确认密码',
  'already_have_account': '已有账户？',
  'enter_your_name': '输入您的全名',
  'confirm_your_password': '确认您的密码',
  'please_enter_name': '请输入您的姓名',
  'password_min_length': '密码必须至少6个字符',
  'passwords_dont_match': '密码不匹配',
  
  // Email Verification
  'verify_email': '验证您的电子邮件',
  'verification_code_sent': '我们已向以下地址发送验证码',
  'enter_code': '输入6位数字代码',
  'verify': '验证',
  'didnt_receive_code': '没有收到代码？',
  'resend': '重新发送',
  'invalid_code': '无效的验证码',
  'verification_success': '电子邮件验证成功！',
  
  // Account Created
  'account_created': '账户已创建！',
  'account_created_message': '您的账户已成功创建。您现在可以开始管理您的财务了。',
  'continue': '继续',
  
  // Two Factor Authentication
  'two_factor_auth': '双因素认证',
  'enter_2fa_code': '输入发送到您电子邮件的6位数字代码',
  'invalid_2fa_code': '无效的认证代码',
  
  // Home Screen
  'total_balance': '总余额',
  'wallets': '钱包',
  'monthly_budget': '月度预算',
  'spent': '已花费',
  'of': '/',
  'quick_actions': '快速操作',
  'income': '收入',
  'expense': '支出',
  'transfer': '转账',
  'recent_transactions': '最近交易',
  'see_all': '查看全部',
  'no_transactions': '还没有交易',
  'add_wallet': '添加钱包',
  
  // Wallets Screen
  'my_wallets': '我的钱包',
  'wallet_type': '钱包类型',
  'balance': '余额',
  'delete_wallet': '删除钱包',
  'edit_wallet': '编辑钱包',
  'wallet_name': '钱包名称',
  'wallet_description': '描述',
  'save': '保存',
  'cancel': '取消',
  'delete': '删除',
  'delete_wallet_confirm': '您确定要删除此钱包吗？',
  'delete_wallet_warning': '此操作无法撤消。',
  
  // Transactions Screen
  'transactions': '交易',
  'all': '全部',
  'today': '今天',
  'this_week': '本周',
  'this_month': '本月',
  'filter': '筛选',
  'category': '类别',
  'amount': '金额',
  'date': '日期',
  'description': '描述',
  
  // Budgets Screen
  'budgets': '预算',
  'add_budget': '添加预算',
  'budget_limit': '预算限额',
  'period': '周期',
  'monthly': '每月',
  'weekly': '每周',
  'daily': '每日',
  'edit_budget': '编辑预算',
  'delete_budget': '删除预算',
  'delete_budget_confirm': '您确定要删除此预算吗？',
  
  // Analytics Screen
  'analytics': '分析',
  'spending_overview': '支出概览',
  'income_vs_expenses': '收入与支出',
  'top_categories': '热门类别',
  'monthly_trend': '月度趋势',
  
  // Settings Screen
  'settings': '设置',
  'account': '账户',
  'personal_information': '个人信息',
  'personal_info_subtitle': '姓名、出生日期',
  'security': '安全',
  'security_subtitle': '密码、生物识别',
  'customise': '自定义',
  'notification': '通知',
  'notification_subtitle': '警报、闹钟和备忘录',
  'preferences': '偏好设置',
  'preferences_subtitle': '货币和语言',
  'data': '数据',
  'data_storage': '数据与存储',
  'data_storage_subtitle': '文件和缓存 (00)',
  'more': '更多',
  'about_stash': '关于 Stash',
  'sign_out': '退出登录',
  'sign_out_confirm': '您确定要退出登录吗？',
  
  // Personal Info Screen
  'phone_number': '电话号码',
  'about': '关于',
  'save_changes': '保存更改',
  'changes_saved': '更改已成功保存',
  
  // Security Screen
  'change_password': '更改密码',
  'two_factor_authentication': '双因素认证',
  '2fa_subtitle': '为您的数据增加额外保护层',
  'login_alerts': '登录警报',
  'login_alerts_subtitle': '有人登录时接收通知',
  'current_password': '当前密码',
  'new_password': '新密码',
  'confirm_new_password': '确认新密码',
  'password_changed': '密码已成功更改',
  'incorrect_password': '当前密码不正确',
  
  // Preferences Screen
  'customize_preferences': '自定义您的偏好设置',
  'appearance': '外观',
  'dark_mode': '深色模式',
  'dark_mode_subtitle': '系统默认',
  'compact_view': '紧凑视图',
  'compact_view_subtitle': '最新数据在顶部',
  'regional': '地区',
  'currency': '货币',
  'language': '语言',
  'in_budget': '预算内',
  'show_cards': '显示卡片',
  'show_cards_subtitle': '像您的卡片一样',
  'dark_mode_enabled': '深色模式已启用',
  'dark_mode_disabled': '深色模式已禁用',
  'currency_changed': '货币已更改为',
  'language_changed': '语言已更改为',
  'select_currency': '选择货币',
  'select_language': '选择语言',
  'currency_locked_title': '货币不可用',
  'currency_locked_message': '目前仅支持菲律宾比索（PHP）。更多货币即将推出！',
  'ok': '确定',
  
  // Notification Screen
  'transaction_alerts': '交易警报',
  'transaction_alerts_subtitle': '交易发生时通知',
  'budget_warnings': '预算警告',
  'budget_warnings_subtitle': '达到预算限额时警告',
  'weekly_reports': '每周报告',
  'weekly_reports_subtitle': '获取每周支出报告',
  'notifications': '通知',
  
  // Data Storage Screen
  'clear_cache': '清除缓存',
  'clear_cache_subtitle': '删除临时文件',
  'export_data': '导出数据',
  'export_data_subtitle': '下载您的财务数据',
  'delete_account': '删除账户',
  'delete_account_subtitle': '永久删除您的账户',
  
  // Categories
  'food': '食品',
  'transportation': '交通',
  'shopping': '购物',
  'entertainment': '娱乐',
  'bills': '账单',
  'health': '健康',
  'education': '教育',
  'other': '其他',
  'salary': '工资',
  'freelance': '自由职业',
  'investment': '投资',
  'gift': '礼物',
  
  // Wallet Types
  'cash': '现金',
  'bank_account': '银行账户',
  'credit_card': '信用卡',
  'e_wallet': '电子钱包',
  
  // Common
  'add': '添加',
  'edit': '编辑',
  'done': '完成',
  'close': '关闭',
  'confirm': '确认',
  'yes': '是',
  'no': '否',
  'search': '搜索',
  'loading': '加载中...',
  'error': '错误',
  'success': '成功',
  'warning': '警告',
  'left': '剩余',
  'wallet': '钱包',
  'budget': '预算',
  'yesterday': '昨天',
  'earlier': '更早',
  'home': '首页',
  
  // Quick Add Popup
  'quick_add': '快速添加',
  'select_category': '选择类别',
  'select_wallet': '选择钱包',
  'select_destination_wallet': '选择目标钱包',
  'from_wallet': '来自钱包',
  'to_wallet': '至钱包',
  'please_fill_all_fields': '请填写所有字段',
  'insufficient_balance': '余额不足',
  'enter_amount': '输入金额',
  'enter_description': '输入描述',
  'no_wallets_available': '没有可用的钱包',
  'create_wallet_first': '请先创建钱包再添加交易。',
  'go_to_wallets': '前往钱包',
  'please_enter_amount': '请输入金额',
  'please_select_category': '请选择类别',
  'please_select_wallet': '请选择钱包',
  'please_select_destination': '请选择目标钱包',
  'please_enter_valid_amount': '请输入有效金额',
  'income_added': '收入添加成功！',
  'expense_added': '支出添加成功！',
  'transfer_completed': '转账完成成功！',
  
  // Home Screen
  'good_day': '美好的一天！',
  'this_month_in': '本月收入',
  'this_month_out': '本月支出',
  'main_wallet': '主钱包',
  'default_wallet': '默认钱包',
  'wallets_total': '个钱包',
  'used': '已使用',
  'add_income': '添加收入',
  'add_expense': '添加支出',
  'add_first_transaction': '添加您的第一笔交易以开始使用',
  
  // Wallets Screen
  'monthly_spending': '月度支出',
  'current_balance': '当前余额',
  
  // Budgets Screen
  'no_budgets_yet': '还没有预算',
  'start_creating_budgets': '开始创建预算以跟踪您的支出',
  'budget_limit_exceeds': '预算限额超过总余额',
  
  // Transactions Screen
  'add_transaction': '添加交易',
  'search_transactions': '搜索交易',
  'no_transactions_found': '未找到交易',
  'all_wallets': '所有钱包',
  
  // Analytics Screen
  'net_savings': '净储蓄',
  'daily_average': '日均值',
  'total_income': '总收入',
  'total_expenses': '总支出',
  'week': '周',
  'month': '月',
  'year': '年',
  'no_data_available': '无可用数据',
  'start_adding_transactions': '开始添加交易以查看分析',
};

// Japanese translations
const Map<String, String> _ja = {
  // Welcome Screen
  'welcome_to': 'ようこそ',
  'app_name': 'Stash',
  'welcome_description': '支出を追跡し、ウォレットを管理し、\n財務をコントロールしましょう。',
  'get_started': '始める',
  'sign_in': 'サインイン',
  'or_continue_with': 'または次を使用して続行',
  'google': 'Google',
  'facebook': 'Facebook',
  
  // Sign In Screen
  'welcome_back': 'おかえりなさい',
  'sign_in_to_continue': 'サインインして続行',
  'email': 'メール',
  'password': 'パスワード',
  'forgot_password': 'パスワードをお忘れですか？',
  'dont_have_account': 'アカウントをお持ちでないですか？',
  'sign_up': 'サインアップ',
  'enter_your_email': 'メールアドレスを入力',
  'enter_your_password': 'パスワードを入力',
  'please_enter_email': 'メールアドレスを入力してください',
  'please_enter_valid_email': '有効なメールアドレスを入力してください',
  'please_enter_password': 'パスワードを入力してください',
  'invalid_credentials': 'メールアドレスまたはパスワードが無効です',
  'login_failed': 'ログインに失敗しました。もう一度お試しください。',
  
  // Sign Up Screen
  'create_account': 'アカウント作成',
  'sign_up_description': 'アカウントを作成して始めましょう',
  'full_name': '氏名',
  'confirm_password': 'パスワード確認',
  'already_have_account': 'すでにアカウントをお持ちですか？',
  'enter_your_name': '氏名を入力',
  'confirm_your_password': 'パスワードを確認',
  'please_enter_name': '氏名を入力してください',
  'password_min_length': 'パスワードは6文字以上である必要があります',
  'passwords_dont_match': 'パスワードが一致しません',
  
  // Email Verification
  'verify_email': 'メールを確認',
  'verification_code_sent': '確認コードを送信しました',
  'enter_code': '6桁のコードを入力',
  'verify': '確認',
  'didnt_receive_code': 'コードが届きませんでしたか？',
  'resend': '再送信',
  'invalid_code': '無効な確認コード',
  'verification_success': 'メールの確認に成功しました！',
  
  // Account Created
  'account_created': 'アカウント作成完了！',
  'account_created_message': 'アカウントが正常に作成されました。財務管理を開始できます。',
  'continue': '続ける',
  
  // Two Factor Authentication
  'two_factor_auth': '二段階認証',
  'enter_2fa_code': 'メールに送信された6桁のコードを入力',
  'invalid_2fa_code': '無効な認証コード',
  
  // Home Screen
  'total_balance': '合計残高',
  'wallets': 'ウォレット',
  'monthly_budget': '月次予算',
  'spent': '使用済み',
  'of': '/',
  'quick_actions': 'クイックアクション',
  'income': '収入',
  'expense': '支出',
  'transfer': '送金',
  'recent_transactions': '最近の取引',
  'see_all': 'すべて表示',
  'no_transactions': 'まだ取引がありません',
  'add_wallet': 'ウォレットを追加',
  
  // Wallets Screen
  'my_wallets': 'マイウォレット',
  'wallet_type': 'ウォレットタイプ',
  'balance': '残高',
  'delete_wallet': 'ウォレットを削除',
  'edit_wallet': 'ウォレットを編集',
  'wallet_name': 'ウォレット名',
  'wallet_description': '説明',
  'save': '保存',
  'cancel': 'キャンセル',
  'delete': '削除',
  'delete_wallet_confirm': 'このウォレットを削除してもよろしいですか？',
  'delete_wallet_warning': 'この操作は元に戻せません。',
  
  // Transactions Screen
  'transactions': '取引',
  'all': 'すべて',
  'today': '今日',
  'this_week': '今週',
  'this_month': '今月',
  'filter': 'フィルター',
  'category': 'カテゴリ',
  'amount': '金額',
  'date': '日付',
  'description': '説明',
  
  // Budgets Screen
  'budgets': '予算',
  'add_budget': '予算を追加',
  'budget_limit': '予算上限',
  'period': '期間',
  'monthly': '月次',
  'weekly': '週次',
  'daily': '日次',
  'edit_budget': '予算を編集',
  'delete_budget': '予算を削除',
  'delete_budget_confirm': 'この予算を削除してもよろしいですか？',
  
  // Analytics Screen
  'analytics': '分析',
  'spending_overview': '支出概要',
  'income_vs_expenses': '収入 vs 支出',
  'top_categories': 'トップカテゴリ',
  'monthly_trend': '月次トレンド',
  
  // Settings Screen
  'settings': '設定',
  'account': 'アカウント',
  'personal_information': '個人情報',
  'personal_info_subtitle': '氏名、生年月日',
  'security': 'セキュリティ',
  'security_subtitle': 'パスワード、生体認証',
  'customise': 'カスタマイズ',
  'notification': '通知',
  'notification_subtitle': 'アラート、アラーム、メモ',
  'preferences': '環境設定',
  'preferences_subtitle': '通貨と言語',
  'data': 'データ',
  'data_storage': 'データとストレージ',
  'data_storage_subtitle': 'ファイルとキャッシュ (00)',
  'more': 'その他',
  'about_stash': 'Stashについて',
  'sign_out': 'サインアウト',
  'sign_out_confirm': 'サインアウトしてもよろしいですか？',
  
  // Personal Info Screen
  'phone_number': '電話番号',
  'about': '自己紹介',
  'save_changes': '変更を保存',
  'changes_saved': '変更が正常に保存されました',
  
  // Security Screen
  'change_password': 'パスワードを変更',
  'two_factor_authentication': '二段階認証',
  '2fa_subtitle': 'データの追加保護層',
  'login_alerts': 'ログインアラート',
  'login_alerts_subtitle': 'ログイン時に通知を受け取る',
  'current_password': '現在のパスワード',
  'new_password': '新しいパスワード',
  'confirm_new_password': '新しいパスワードを確認',
  'password_changed': 'パスワードが正常に変更されました',
  'incorrect_password': '現在のパスワードが正しくありません',
  
  // Preferences Screen
  'customize_preferences': '環境設定をカスタマイズ',
  'appearance': '外観',
  'dark_mode': 'ダークモード',
  'dark_mode_subtitle': 'システムのデフォルト',
  'compact_view': 'コンパクトビュー',
  'compact_view_subtitle': '最新のデータが上部に表示されます',
  'regional': '地域',
  'currency': '通貨',
  'language': '言語',
  'in_budget': '予算内',
  'show_cards': 'カードを表示',
  'show_cards_subtitle': 'カードの一部になったかのように',
  'dark_mode_enabled': 'ダークモードが有効になりました',
  'dark_mode_disabled': 'ダークモードが無効になりました',
  'currency_changed': '通貨が変更されました：',
  'language_changed': '言語が変更されました：',
  'select_currency': '通貨を選択',
  'select_language': '言語を選択',
  'currency_locked_title': '通貨は利用できません',
  'currency_locked_message': '現在、フィリピンペソ（PHP）のみご利用いただけます。より多くの通貨が近日公開予定です！',
  'ok': 'OK',
  
  // Notification Screen
  'transaction_alerts': '取引アラート',
  'transaction_alerts_subtitle': '取引発生時に通知',
  'budget_warnings': '予算警告',
  'budget_warnings_subtitle': '予算上限に達したときに警告',
  'weekly_reports': '週次レポート',
  'weekly_reports_subtitle': '週次支出レポートを受け取る',
  'notifications': '通知',
  
  // Data Storage Screen
  'clear_cache': 'キャッシュをクリア',
  'clear_cache_subtitle': '一時ファイルを削除',
  'export_data': 'データをエクスポート',
  'export_data_subtitle': '財務データをダウンロード',
  'delete_account': 'アカウントを削除',
  'delete_account_subtitle': 'アカウントを完全に削除',
  
  // Categories
  'food': '食費',
  'transportation': '交通費',
  'shopping': '買い物',
  'entertainment': '娯楽',
  'bills': '請求書',
  'health': '健康',
  'education': '教育',
  'other': 'その他',
  'salary': '給与',
  'freelance': 'フリーランス',
  'investment': '投資',
  'gift': '贈り物',
  
  // Wallet Types
  'cash': '現金',
  'bank_account': '銀行口座',
  'credit_card': 'クレジットカード',
  'e_wallet': '電子ウォレット',
  
  // Common
  'add': '追加',
  'edit': '編集',
  'done': '完了',
  'close': '閉じる',
  'confirm': '確認',
  'yes': 'はい',
  'no': 'いいえ',
  'search': '検索',
  'loading': '読み込み中...',
  'error': 'エラー',
  'success': '成功',
  'warning': '警告',
  'left': '残り',
  'wallet': 'ウォレット',
  'budget': '予算',
  'yesterday': '昨日',
  'earlier': 'それ以前',
  'home': 'ホーム',
  
  // Quick Add Popup
  'quick_add': 'クイック追加',
  'select_category': 'カテゴリを選択',
  'select_wallet': 'ウォレットを選択',
  'select_destination_wallet': '送金先ウォレットを選択',
  'from_wallet': '送金元ウォレット',
  'to_wallet': '送金先ウォレット',
  'please_fill_all_fields': 'すべてのフィールドを入力してください',
  'insufficient_balance': '残高不足',
  'enter_amount': '金額を入力',
  'enter_description': '説明を入力',
  'no_wallets_available': '利用可能なウォレットがありません',
  'create_wallet_first': '取引を追加する前に、まずウォレットを作成してください。',
  'go_to_wallets': 'ウォレットへ移動',
  'please_enter_amount': '金額を入力してください',
  'please_select_category': 'カテゴリを選択してください',
  'please_select_wallet': 'ウォレットを選択してください',
  'please_select_destination': '送金先ウォレットを選択してください',
  'please_enter_valid_amount': '有効な金額を入力してください',
  'income_added': '収入が正常に追加されました！',
  'expense_added': '支出が正常に追加されました！',
  'transfer_completed': '送金が正常に完了しました！',
  
  // Home Screen
  'good_day': '良い一日を！',
  'this_month_in': '今月の収入',
  'this_month_out': '今月の支出',
  'main_wallet': 'メインウォレット',
  'default_wallet': 'デフォルトウォレット',
  'wallets_total': 'ウォレット合計',
  'used': '使用済み',
  'add_income': '収入を追加',
  'add_expense': '支出を追加',
  'add_first_transaction': '最初の取引を追加して始めましょう',
  
  // Wallets Screen
  'monthly_spending': '月次支出',
  'current_balance': '現在の残高',
  
  // Budgets Screen
  'no_budgets_yet': 'まだ予算がありません',
  'start_creating_budgets': '予算を作成して支出を追跡しましょう',
  'budget_limit_exceeds': '予算上限が合計残高を超えています',
  
  // Transactions Screen
  'add_transaction': '取引を追加',
  'search_transactions': '取引を検索',
  'no_transactions_found': '取引が見つかりません',
  'all_wallets': 'すべてのウォレット',
  
  // Analytics Screen
  'net_savings': '純貯蓄',
  'daily_average': '日次平均',
  'total_income': '総収入',
  'total_expenses': '総支出',
  'week': '週',
  'month': '月',
  'year': '年',
  'no_data_available': 'データがありません',
  'start_adding_transactions': '取引を追加して分析を表示しましょう',
};

// Korean translations
const Map<String, String> _ko = {
  // Welcome Screen
  'welcome_to': '환영합니다',
  'app_name': 'Stash',
  'welcome_description': '지출을 추적하고 지갑을 관리하며\n재정을 통제하세요.',
  'get_started': '시작하기',
  'sign_in': '로그인',
  'or_continue_with': '또는 다음으로 계속',
  'google': 'Google',
  'facebook': 'Facebook',
  
  // Sign In Screen
  'welcome_back': '돌아오신 것을 환영합니다',
  'sign_in_to_continue': '계속하려면 로그인하세요',
  'email': '이메일',
  'password': '비밀번호',
  'forgot_password': '비밀번호를 잊으셨나요?',
  'dont_have_account': '계정이 없으신가요? ',
  'sign_up': '가입하기',
  'enter_your_email': '이메일을 입력하세요',
  'enter_your_password': '비밀번호를 입력하세요',
  'please_enter_email': '이메일을 입력해주세요',
  'please_enter_valid_email': '유효한 이메일을 입력해주세요',
  'please_enter_password': '비밀번호를 입력해주세요',
  'invalid_credentials': '이메일 또는 비밀번호가 잘못되었습니다',
  'login_failed': '로그인에 실패했습니다. 다시 시도해주세요.',
  
  // Sign Up Screen
  'create_account': '계정 만들기',
  'sign_up_description': '시작하려면 계정을 만드세요',
  'full_name': '성명',
  'confirm_password': '비밀번호 확인',
  'already_have_account': '이미 계정이 있으신가요? ',
  'enter_your_name': '성명을 입력하세요',
  'confirm_your_password': '비밀번호를 확인하세요',
  'please_enter_name': '이름을 입력해주세요',
  'password_min_length': '비밀번호는 최소 6자 이상이어야 합니다',
  'passwords_dont_match': '비밀번호가 일치하지 않습니다',
  
  // Email Verification
  'verify_email': '이메일 인증',
  'verification_code_sent': '인증 코드를 보냈습니다',
  'enter_code': '6자리 코드를 입력하세요',
  'verify': '인증',
  'didnt_receive_code': '코드를 받지 못하셨나요? ',
  'resend': '재전송',
  'invalid_code': '잘못된 인증 코드',
  'verification_success': '이메일이 성공적으로 인증되었습니다!',
  
  // Account Created
  'account_created': '계정이 생성되었습니다!',
  'account_created_message': '계정이 성공적으로 생성되었습니다. 이제 재정 관리를 시작할 수 있습니다.',
  'continue': '계속',
  
  // Two Factor Authentication
  'two_factor_auth': '2단계 인증',
  'enter_2fa_code': '이메일로 전송된 6자리 코드를 입력하세요',
  'invalid_2fa_code': '잘못된 인증 코드',
  
  // Home Screen
  'total_balance': '총 잔액',
  'wallets': '지갑',
  'monthly_budget': '월간 예산',
  'spent': '지출',
  'of': '/',
  'quick_actions': '빠른 작업',
  'income': '수입',
  'expense': '지출',
  'transfer': '이체',
  'recent_transactions': '최근 거래',
  'see_all': '모두 보기',
  'no_transactions': '아직 거래가 없습니다',
  'add_wallet': '지갑 추가',
  
  // Wallets Screen
  'my_wallets': '내 지갑',
  'wallet_type': '지갑 유형',
  'balance': '잔액',
  'delete_wallet': '지갑 삭제',
  'edit_wallet': '지갑 편집',
  'wallet_name': '지갑 이름',
  'wallet_description': '설명',
  'save': '저장',
  'cancel': '취소',
  'delete': '삭제',
  'delete_wallet_confirm': '이 지갑을 삭제하시겠습니까?',
  'delete_wallet_warning': '이 작업은 취소할 수 없습니다.',
  
  // Transactions Screen
  'transactions': '거래',
  'all': '전체',
  'today': '오늘',
  'this_week': '이번 주',
  'this_month': '이번 달',
  'filter': '필터',
  'category': '카테고리',
  'amount': '금액',
  'date': '날짜',
  'description': '설명',
  
  // Budgets Screen
  'budgets': '예산',
  'add_budget': '예산 추가',
  'budget_limit': '예산 한도',
  'period': '기간',
  'monthly': '월간',
  'weekly': '주간',
  'daily': '일간',
  'edit_budget': '예산 편집',
  'delete_budget': '예산 삭제',
  'delete_budget_confirm': '이 예산을 삭제하시겠습니까?',
  
  // Analytics Screen
  'analytics': '분석',
  'spending_overview': '지출 개요',
  'income_vs_expenses': '수입 vs 지출',
  'top_categories': '상위 카테고리',
  'monthly_trend': '월간 추세',
  
  // Settings Screen
  'settings': '설정',
  'account': '계정',
  'personal_information': '개인 정보',
  'personal_info_subtitle': '이름, 생년월일',
  'security': '보안',
  'security_subtitle': '비밀번호, 생체 인증',
  'customise': '사용자 지정',
  'notification': '알림',
  'notification_subtitle': '알림, 알람 및 메모',
  'preferences': '환경설정',
  'preferences_subtitle': '통화 및 언어',
  'data': '데이터',
  'data_storage': '데이터 및 저장소',
  'data_storage_subtitle': '파일 및 캐시 (00)',
  'more': '더보기',
  'about_stash': 'Stash 정보',
  'sign_out': '로그아웃',
  'sign_out_confirm': '로그아웃하시겠습니까?',
  
  // Personal Info Screen
  'phone_number': '전화번호',
  'about': '소개',
  'save_changes': '변경사항 저장',
  'changes_saved': '변경사항이 성공적으로 저장되었습니다',
  
  // Security Screen
  'change_password': '비밀번호 변경',
  'two_factor_authentication': '2단계 인증',
  '2fa_subtitle': '데이터를 위한 추가 보호 계층',
  'login_alerts': '로그인 알림',
  'login_alerts_subtitle': '누군가 로그인할 때 알림 받기',
  'current_password': '현재 비밀번호',
  'new_password': '새 비밀번호',
  'confirm_new_password': '새 비밀번호 확인',
  'password_changed': '비밀번호가 성공적으로 변경되었습니다',
  'incorrect_password': '현재 비밀번호가 올바르지 않습니다',
  
  // Preferences Screen
  'customize_preferences': '환경설정 사용자 지정',
  'appearance': '외관',
  'dark_mode': '다크 모드',
  'dark_mode_subtitle': '시스템 기본값',
  'compact_view': '컴팩트 뷰',
  'compact_view_subtitle': '최신 데이터가 맨 위에 표시됩니다',
  'regional': '지역',
  'currency': '통화',
  'language': '언어',
  'in_budget': '예산 내',
  'show_cards': '카드 표시',
  'show_cards_subtitle': '카드의 일부처럼',
  'dark_mode_enabled': '다크 모드가 활성화되었습니다',
  'dark_mode_disabled': '다크 모드가 비활성화되었습니다',
  'currency_changed': '통화가 변경되었습니다:',
  'language_changed': '언어가 변경되었습니다:',
  'select_currency': '통화 선택',
  'select_language': '언어 선택',
  'currency_locked_title': '통화를 사용할 수 없음',
  'currency_locked_message': '현재 필리핀 페소(PHP)만 사용할 수 있습니다. 더 많은 통화가 곧 제공될 예정입니다!',
  'ok': '확인',
  
  // Notification Screen
  'transaction_alerts': '거래 알림',
  'transaction_alerts_subtitle': '거래 발생 시 알림',
  'budget_warnings': '예산 경고',
  'budget_warnings_subtitle': '예산 한도에 도달하면 알림',
  'weekly_reports': '주간 보고서',
  'weekly_reports_subtitle': '주간 지출 보고서 받기',
  'notifications': '알림',
  
  // Data Storage Screen
  'clear_cache': '캐시 지우기',
  'clear_cache_subtitle': '임시 파일 제거',
  'export_data': '데이터 내보내기',
  'export_data_subtitle': '금융 데이터 다운로드',
  'delete_account': '계정 삭제',
  'delete_account_subtitle': '계정을 영구적으로 삭제',
  
  // Categories
  'food': '음식',
  'transportation': '교통',
  'shopping': '쇼핑',
  'entertainment': '오락',
  'bills': '청구서',
  'health': '건강',
  'education': '교육',
  'other': '기타',
  'salary': '급여',
  'freelance': '프리랜서',
  'investment': '투자',
  'gift': '선물',
  
  // Wallet Types
  'cash': '현금',
  'bank_account': '은행 계좌',
  'credit_card': '신용카드',
  'e_wallet': '전자 지갑',
  
  // Common
  'add': '추가',
  'edit': '편집',
  'done': '완료',
  'close': '닫기',
  'confirm': '확인',
  'yes': '예',
  'no': '아니오',
  'search': '검색',
  'loading': '로딩 중...',
  'error': '오류',
  'success': '성공',
  'warning': '경고',
  'left': '남음',
  'wallet': '지갑',
  'budget': '예산',
  'yesterday': '어제',
  'earlier': '이전',
  'home': '홈',
  
  // Quick Add Popup
  'quick_add': '빠른 추가',
  'select_category': '카테고리 선택',
  'select_wallet': '지갑 선택',
  'select_destination_wallet': '대상 지갑 선택',
  'from_wallet': '출발 지갑',
  'to_wallet': '도착 지갑',
  'please_fill_all_fields': '모든 필드를 입력해주세요',
  'insufficient_balance': '잔액 부족',
  'enter_amount': '금액 입력',
  'enter_description': '설명 입력',
  'no_wallets_available': '사용 가능한 지갑 없음',
  'create_wallet_first': '거래를 추가하기 전에 먼저 지갑을 만들어주세요.',
  'go_to_wallets': '지갑으로 이동',
  'please_enter_amount': '금액을 입력해주세요',
  'please_select_category': '카테고리를 선택해주세요',
  'please_select_wallet': '지갑을 선택해주세요',
  'please_select_destination': '대상 지갑을 선택해주세요',
  'please_enter_valid_amount': '유효한 금액을 입력해주세요',
  'income_added': '수입이 성공적으로 추가되었습니다!',
  'expense_added': '지출이 성공적으로 추가되었습니다!',
  'transfer_completed': '이체가 성공적으로 완료되었습니다!',
  
  // Home Screen
  'good_day': '좋은 하루 되세요!',
  'this_month_in': '이번 달 수입',
  'this_month_out': '이번 달 지출',
  'main_wallet': '메인 지갑',
  'default_wallet': '기본 지갑',
  'wallets_total': '총 지갑',
  'used': '사용됨',
  'add_income': '수입 추가',
  'add_expense': '지출 추가',
  'add_first_transaction': '첫 거래를 추가하여 시작하세요',
  
  // Wallets Screen
  'monthly_spending': '월간 지출',
  'current_balance': '현재 잔액',
  
  // Budgets Screen
  'no_budgets_yet': '아직 예산이 없습니다',
  'start_creating_budgets': '예산을 만들어 지출을 추적하세요',
  'budget_limit_exceeds': '예산 한도가 총 잔액을 초과합니다',
  
  // Transactions Screen
  'add_transaction': '거래 추가',
  'search_transactions': '거래 검색',
  'no_transactions_found': '거래를 찾을 수 없습니다',
  'all_wallets': '모든 지갑',
  
  // Analytics Screen
  'net_savings': '순 저축',
  'daily_average': '일일 평균',
  'total_income': '총 수입',
  'total_expenses': '총 지출',
  'week': '주',
  'month': '월',
  'year': '년',
  'no_data_available': '사용 가능한 데이터 없음',
  'start_adding_transactions': '거래를 추가하여 분석을 확인하세요',
};
