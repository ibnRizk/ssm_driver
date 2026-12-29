import '../../../config/locale/app_localizations.dart';

/// Translation-key wrappers. Every getter must have a matching key in
/// `lang/en.json` **and** `lang/ar.json`, or it renders `"<key> not found"`.
///
/// Keep this file and the JSON files in lockstep — that is the whole contract.
abstract class Strings {
  // --- App ---
  static const String _appName = 'app_name';
  static String get appName => _appName.tr;

  // --- Common actions ---
  static const String _ok = 'ok';
  static String get ok => _ok.tr;

  static const String _cancel = 'cancel';
  static String get cancel => _cancel.tr;

  static const String _confirm = 'confirm';
  static String get confirm => _confirm.tr;

  static const String _retry = 'retry';
  static String get retry => _retry.tr;

  static const String _save = 'save';
  static String get save => _save.tr;

  static const String _delete = 'delete';
  static String get delete => _delete.tr;

  static const String _search = 'search';
  static String get search => _search.tr;

  static const String _loading = 'loading';
  static String get loading => _loading.tr;

  // --- Errors / empty states ---
  static const String _noInternetConnection = 'no_internet_connection';
  static String get noInternetConnection => _noInternetConnection.tr;

  static const String _somethingWentWrong = 'something_went_wrong';
  static String get somethingWentWrong => _somethingWentWrong.tr;

  static const String _requestCancelled = 'request_cancelled';
  static String get requestCancelled => _requestCancelled.tr;

  static const String _noDataFound = 'no_data_found';
  static String get noDataFound => _noDataFound.tr;

  static const String _noResults = 'no_results';
  static String get noResults => _noResults.tr;

  // --- Settings ---
  static const String _language = 'language';
  static String get language => _language.tr;

  static const String _english = 'english';
  static String get english => _english.tr;

  static const String _arabic = 'arabic';
  static String get arabic => _arabic.tr;

  static const String _settings = 'settings';
  static String get settings => _settings.tr;

  static const String _theme = 'theme';
  static String get theme => _theme.tr;

  // --- Bottom navigation ---
  static const String _navHome = 'nav_home';
  static String get navHome => _navHome.tr;

  static const String _navOrders = 'nav_orders';
  static String get navOrders => _navOrders.tr;

  static const String _navParcels = 'nav_parcels';
  static String get navParcels => _navParcels.tr;

  static const String _navSubscriptions = 'nav_subscriptions';
  static String get navSubscriptions => _navSubscriptions.tr;

  static const String _navEarnings = 'nav_earnings';
  static String get navEarnings => _navEarnings.tr;

  static const String _navProfile = 'nav_profile';
  static String get navProfile => _navProfile.tr;

  // --- Auth ---
  static const String _authDriverGreeting = 'auth_driver_greeting';
  static String get authDriverGreeting => _authDriverGreeting.tr;

  static const String _authWelcomeTitle = 'auth_welcome_title';
  static String get authWelcomeTitle => _authWelcomeTitle.tr;

  static const String _authWelcomeSubtitle = 'auth_welcome_subtitle';
  static String get authWelcomeSubtitle => _authWelcomeSubtitle.tr;

  static const String _authPhoneLabel = 'auth_phone_label';
  static String get authPhoneLabel => _authPhoneLabel.tr;

  static const String _authPhoneHint = 'auth_phone_hint';
  static String get authPhoneHint => _authPhoneHint.tr;

  static const String _authContinue = 'auth_continue';
  static String get authContinue => _authContinue.tr;

  static const String _authFooterSecure = 'auth_footer_secure';
  static String get authFooterSecure => _authFooterSecure.tr;

  static const String _authFooterTagline = 'auth_footer_tagline';
  static String get authFooterTagline => _authFooterTagline.tr;

  static const String _authNoAccount = 'auth_no_account';
  static String get authNoAccount => _authNoAccount.tr;

  static const String _authCreateAccountLink = 'auth_create_account_link';
  static String get authCreateAccountLink => _authCreateAccountLink.tr;

  static const String _authTermsNotice = 'auth_terms_notice';
  static String get authTermsNotice => _authTermsNotice.tr;

  static const String _authRegisterTitle = 'auth_register_title';
  static String get authRegisterTitle => _authRegisterTitle.tr;

  static const String _authRegisterSubtitle = 'auth_register_subtitle';
  static String get authRegisterSubtitle => _authRegisterSubtitle.tr;

  static const String _authFullNameLabel = 'auth_full_name_label';
  static String get authFullNameLabel => _authFullNameLabel.tr;

  static const String _authFullNameHint = 'auth_full_name_hint';
  static String get authFullNameHint => _authFullNameHint.tr;

  static const String _authRegionLabel = 'auth_region_label';
  static String get authRegionLabel => _authRegionLabel.tr;

  static const String _authRegionHint = 'auth_region_hint';
  static String get authRegionHint => _authRegionHint.tr;

  static const String _authRegionLoading = 'auth_region_loading';
  static String get authRegionLoading => _authRegionLoading.tr;

  static const String _authRegionEmpty = 'auth_region_empty';
  static String get authRegionEmpty => _authRegionEmpty.tr;

  static const String _authVehicleTypeLoading = 'auth_vehicle_type_loading';
  static String get authVehicleTypeLoading => _authVehicleTypeLoading.tr;

  static const String _authVehicleTypeEmpty = 'auth_vehicle_type_empty';
  static String get authVehicleTypeEmpty => _authVehicleTypeEmpty.tr;

  static const String _authRegisterButton = 'auth_register_button';
  static String get authRegisterButton => _authRegisterButton.tr;

  static const String _authHaveAccount = 'auth_have_account';
  static String get authHaveAccount => _authHaveAccount.tr;

  static const String _authLoginLink = 'auth_login_link';
  static String get authLoginLink => _authLoginLink.tr;

  static const String _authRegisterPrompt = 'auth_register_prompt';
  static String get authRegisterPrompt => _authRegisterPrompt.tr;

  static const String _authFirstNameLabel = 'auth_first_name_label';
  static String get authFirstNameLabel => _authFirstNameLabel.tr;

  static const String _authFirstNameHint = 'auth_first_name_hint';
  static String get authFirstNameHint => _authFirstNameHint.tr;

  static const String _authLastNameLabel = 'auth_last_name_label';
  static String get authLastNameLabel => _authLastNameLabel.tr;

  static const String _authLastNameHint = 'auth_last_name_hint';
  static String get authLastNameHint => _authLastNameHint.tr;

  static const String _authEmailLabel = 'auth_email_label';
  static String get authEmailLabel => _authEmailLabel.tr;

  static const String _authEmailHint = 'auth_email_hint';
  static String get authEmailHint => _authEmailHint.tr;

  static const String _authIdentityTypeLabel = 'auth_identity_type_label';
  static String get authIdentityTypeLabel => _authIdentityTypeLabel.tr;

  static const String _authIdentityTypeHint = 'auth_identity_type_hint';
  static String get authIdentityTypeHint => _authIdentityTypeHint.tr;

  static const String _authIdentityTypeNid = 'auth_identity_type_nid';
  static String get authIdentityTypeNid => _authIdentityTypeNid.tr;

  static const String _authIdentityTypePassport =
      'auth_identity_type_passport';
  static String get authIdentityTypePassport => _authIdentityTypePassport.tr;

  static const String _authIdentityTypeDrivingLicense =
      'auth_identity_type_driving_license';
  static String get authIdentityTypeDrivingLicense =>
      _authIdentityTypeDrivingLicense.tr;

  static const String _authIdentityNumberLabel = 'auth_identity_number_label';
  static String get authIdentityNumberLabel => _authIdentityNumberLabel.tr;

  static const String _authIdentityNumberHint = 'auth_identity_number_hint';
  static String get authIdentityNumberHint => _authIdentityNumberHint.tr;

  static const String _authPasswordLabel = 'auth_password_label';
  static String get authPasswordLabel => _authPasswordLabel.tr;

  static const String _authPasswordHint = 'auth_password_hint';
  static String get authPasswordHint => _authPasswordHint.tr;

  static const String _authVehicleTypeLabel = 'auth_vehicle_type_label';
  static String get authVehicleTypeLabel => _authVehicleTypeLabel.tr;

  static const String _authVehicleTypeHint = 'auth_vehicle_type_hint';
  static String get authVehicleTypeHint => _authVehicleTypeHint.tr;

  static const String _authRegisterSuccessLogin = 'auth_register_success_login';
  static String get authRegisterSuccessLogin => _authRegisterSuccessLogin.tr;

  // --- Onboarding / approval gate ---
  static const String _onboardingPendingTitle = 'onboarding_pending_title';
  static String get onboardingPendingTitle => _onboardingPendingTitle.tr;

  static const String _onboardingPendingSubtitle =
      'onboarding_pending_subtitle';
  static String get onboardingPendingSubtitle =>
      _onboardingPendingSubtitle.tr;

  static const String _onboardingRejectedTitle = 'onboarding_rejected_title';
  static String get onboardingRejectedTitle => _onboardingRejectedTitle.tr;

  static const String _onboardingRejectedSubtitle =
      'onboarding_rejected_subtitle';
  static String get onboardingRejectedSubtitle =>
      _onboardingRejectedSubtitle.tr;

  static const String _onboardingRejectionReason =
      'onboarding_rejection_reason';

  /// `{reason}` is replaced with the backend's `rejection_reason`.
  static String onboardingRejectionReason(String reason) =>
      _onboardingRejectionReason.tr.replaceFirst('{reason}', reason);

  static const String _onboardingRefresh = 'onboarding_refresh';
  static String get onboardingRefresh => _onboardingRefresh.tr;

  // --- Splash ---
  static const String _splashTitle = 'splash_title';
  static String get splashTitle => _splashTitle.tr;

  static const String _splashTagline = 'splash_tagline';
  static String get splashTagline => _splashTagline.tr;

  // --- Home / driver dashboard ---
  static const String _homeGreeting = 'home_greeting';

  /// `{name}` in the translation is replaced with the driver's first name.
  static String homeGreeting(String name) =>
      _homeGreeting.tr.replaceFirst('{name}', name);

  /// Until the profile (and so the name) has loaded.
  static const String _homeGreetingNoName = 'home_greeting_no_name';
  static String get homeGreetingNoName => _homeGreetingNoName.tr;

  static const String _homeDateLocation = 'home_date_location';
  static String get homeDateLocation => _homeDateLocation.tr;

  static const String _homeStatusOnline = 'home_status_online';
  static String get homeStatusOnline => _homeStatusOnline.tr;

  static const String _homeStatOrdersLabel = 'home_stat_orders_label';
  static String get homeStatOrdersLabel => _homeStatOrdersLabel.tr;

  static const String _homeStatIncentivesLabel = 'home_stat_incentives_label';
  static String get homeStatIncentivesLabel => _homeStatIncentivesLabel.tr;

  static const String _homeStatParcelsLabel = 'home_stat_parcels_label';
  static String get homeStatParcelsLabel => _homeStatParcelsLabel.tr;

  static const String _homeStatRatingLabel = 'home_stat_rating_label';
  static String get homeStatRatingLabel => _homeStatRatingLabel.tr;

  static const String _homeStartButton = 'home_start_button';
  static String get homeStartButton => _homeStartButton.tr;

  static const String _homeRecentActivityTitle = 'home_recent_activity_title';
  static String get homeRecentActivityTitle => _homeRecentActivityTitle.tr;

  static const String _homeViewAll = 'home_view_all';
  static String get homeViewAll => _homeViewAll.tr;

  static const String _homeActivityTitle = 'home_activity_title';
  static String get homeActivityTitle => _homeActivityTitle.tr;

  static const String _homeActivitySubtitle = 'home_activity_subtitle';

  /// `{count}` and `{store}` in the translation are replaced with the live
  /// parcel count and store name.
  static String homeActivitySubtitle(int count, String store) =>
      _homeActivitySubtitle.tr
          .replaceFirst('{count}', '$count')
          .replaceFirst('{store}', store);

  /// For a round from several (or unnamed) shipping companies.
  static const String _homeActivityCount = 'home_activity_count';
  static String homeActivityCount(int count) =>
      _homeActivityCount.tr.replaceFirst('{count}', '$count');

  static const String _homeCashTotalLabel = 'home_cash_total_label';
  static String get homeCashTotalLabel => _homeCashTotalLabel.tr;

  // --- Incoming order ---
  static const String _orderNewTitle = 'order_new_title';
  static String get orderNewTitle => _orderNewTitle.tr;

  static const String _orderAssignmentTitle = 'order_assignment_title';
  static String get orderAssignmentTitle => _orderAssignmentTitle.tr;

  static const String _orderAssignmentSubtitle = 'order_assignment_subtitle';
  static String get orderAssignmentSubtitle => _orderAssignmentSubtitle.tr;

  static const String _orderEtaLabel = 'order_eta_label';

  /// `{minutes}` in the translation is replaced with the expected pickup
  /// time, in minutes.
  static String orderEtaLabel(int minutes) =>
      _orderEtaLabel.tr.replaceFirst('{minutes}', '$minutes');

  static const String _orderDestinationLabel = 'order_destination_label';
  static String get orderDestinationLabel => _orderDestinationLabel.tr;

  static const String _orderContentsLabel = 'order_contents_label';
  static String get orderContentsLabel => _orderContentsLabel.tr;

  static const String _orderContentsValue = 'order_contents_value';

  /// `{count}` in the translation is replaced with the item count.
  static String orderContentsValue(int count) =>
      _orderContentsValue.tr.replaceFirst('{count}', '$count');

  static const String _orderCodLabel = 'order_cod_label';
  static String get orderCodLabel => _orderCodLabel.tr;

  static const String _orderAcceptButton = 'order_accept_button';
  static String get orderAcceptButton => _orderAcceptButton.tr;

  static const String _orderRejectButton = 'order_reject_button';
  static String get orderRejectButton => _orderRejectButton.tr;

  static const String _orderRejectFooterNote = 'order_reject_footer_note';
  static String get orderRejectFooterNote => _orderRejectFooterNote.tr;

  // --- Order trip details ---
  static const String _orderDetailsTitle = 'order_details_title';
  static String get orderDetailsTitle => _orderDetailsTitle.tr;

  static const String _orderStepLabel = 'order_step_label';

  /// `{step}` in the translation is replaced with the step number.
  static String orderStepLabel(int step) =>
      _orderStepLabel.tr.replaceFirst('{step}', '$step');

  static const String _orderPickupTitle = 'order_pickup_title';
  static String get orderPickupTitle => _orderPickupTitle.tr;

  static const String _orderDeliveryTitle = 'order_delivery_title';
  static String get orderDeliveryTitle => _orderDeliveryTitle.tr;

  static const String _orderMapButton = 'order_map_button';
  static String get orderMapButton => _orderMapButton.tr;

  static const String _orderCallButton = 'order_call_button';
  static String get orderCallButton => _orderCallButton.tr;

  static const String _orderCodCashNote = 'order_cod_cash_note';
  static String get orderCodCashNote => _orderCodCashNote.tr;

  static const String _orderNavigateToStoreButton =
      'order_navigate_to_store_button';
  static String get orderNavigateToStoreButton =>
      _orderNavigateToStoreButton.tr;

  // --- Navigate to store ---
  static const String _orderNavigateTitle = 'order_navigate_title';
  static String get orderNavigateTitle => _orderNavigateTitle.tr;

  static const String _orderPickupPointLabel = 'order_pickup_point_label';
  static String get orderPickupPointLabel => _orderPickupPointLabel.tr;

  static const String _orderDistanceLabel = 'order_distance_label';
  static String get orderDistanceLabel => _orderDistanceLabel.tr;

  static const String _orderEtaTimeLabel = 'order_eta_time_label';
  static String get orderEtaTimeLabel => _orderEtaTimeLabel.tr;

  static const String _orderOpenGoogleMapsButton =
      'order_open_google_maps_button';
  static String get orderOpenGoogleMapsButton =>
      _orderOpenGoogleMapsButton.tr;

  static const String _orderNavigateWarningNote =
      'order_navigate_warning_note';
  static String get orderNavigateWarningNote => _orderNavigateWarningNote.tr;

  // --- Pickup confirmation ---
  static const String _orderPickupConfirmTitle = 'order_pickup_confirm_title';
  static String get orderPickupConfirmTitle => _orderPickupConfirmTitle.tr;

  static const String _orderStepOfLabel = 'order_step_of_label';

  /// `{step}` and `{total}` in the translation are replaced with the
  /// current step and the total step count.
  static String orderStepOfLabel(int step, int total) => _orderStepOfLabel.tr
      .replaceFirst('{step}', '$step')
      .replaceFirst('{total}', '$total');

  static const String _orderPackageReadyTitle = 'order_package_ready_title';
  static String get orderPackageReadyTitle => _orderPackageReadyTitle.tr;

  static const String _orderVerificationTitle = 'order_verification_title';
  static String get orderVerificationTitle => _orderVerificationTitle.tr;

  static const String _orderVerifyBagCount = 'order_verify_bag_count';
  static String get orderVerifyBagCount => _orderVerifyBagCount.tr;

  static const String _orderVerifySealedCondition =
      'order_verify_sealed_condition';
  static String get orderVerifySealedCondition =>
      _orderVerifySealedCondition.tr;

  static const String _orderVerifyNumberMatches =
      'order_verify_number_matches';
  static String get orderVerifyNumberMatches => _orderVerifyNumberMatches.tr;

  static const String _orderConfirmInfoBanner = 'order_confirm_info_banner';
  static String get orderConfirmInfoBanner => _orderConfirmInfoBanner.tr;

  static const String _orderPickupConfirmButton =
      'order_pickup_confirm_button';
  static String get orderPickupConfirmButton => _orderPickupConfirmButton.tr;

  static const String _orderReportProblemButton =
      'order_report_problem_button';
  static String get orderReportProblemButton => _orderReportProblemButton.tr;

  static const String _orderReportProblemSubmit = 'order_report_problem_submit';
  static String get orderReportProblemSubmit => _orderReportProblemSubmit.tr;

  static const String _orderReportProblemSent = 'order_report_problem_sent';
  static String get orderReportProblemSent => _orderReportProblemSent.tr;

  static const String _orderReportProblemNoReasons =
      'order_report_problem_no_reasons';
  static String get orderReportProblemNoReasons =>
      _orderReportProblemNoReasons.tr;

  static const String _orderReportProblemNoteHint = 'order_report_problem_note_hint';
  static String get orderReportProblemNoteHint => _orderReportProblemNoteHint.tr;

  static const String _orderReleaseButton = 'order_release_button';
  static String get orderReleaseButton => _orderReleaseButton.tr;

  static const String _orderFailDeliveryButton = 'order_fail_delivery_button';
  static String get orderFailDeliveryButton => _orderFailDeliveryButton.tr;

  static const String _orderReleaseConfirmTitle = 'order_release_confirm_title';
  static String get orderReleaseConfirmTitle => _orderReleaseConfirmTitle.tr;

  static const String _orderReleaseConfirmBody = 'order_release_confirm_body';
  static String get orderReleaseConfirmBody => _orderReleaseConfirmBody.tr;

  static const String _orderFailDeliveryConfirmTitle = 'order_fail_delivery_confirm_title';
  static String get orderFailDeliveryConfirmTitle => _orderFailDeliveryConfirmTitle.tr;

  static const String _orderFailDeliveryConfirmBody = 'order_fail_delivery_confirm_body';
  static String get orderFailDeliveryConfirmBody => _orderFailDeliveryConfirmBody.tr;

  static const String _orderGiveUpNoteHint = 'order_give_up_note_hint';

  /// `{min}` in the translation is replaced with the minimum length.
  static String orderGiveUpNoteHint(int min) =>
      _orderGiveUpNoteHint.tr.replaceFirst('{min}', '$min');

  static const String _orderGiveUpNoteTooShort = 'order_give_up_note_too_short';

  /// `{min}` in the translation is replaced with the minimum length.
  static String orderGiveUpNoteTooShort(int min) =>
      _orderGiveUpNoteTooShort.tr.replaceFirst('{min}', '$min');

  static const String _orderGiveUpConfirmQuestion =
      'order_give_up_confirm_question';
  static String get orderGiveUpConfirmQuestion =>
      _orderGiveUpConfirmQuestion.tr;

  static const String _orderGiveUpRecordedWarning =
      'order_give_up_recorded_warning';
  static String get orderGiveUpRecordedWarning =>
      _orderGiveUpRecordedWarning.tr;

  static const String _orderGiveUpKeepOrder = 'order_give_up_keep_order';
  static String get orderGiveUpKeepOrder => _orderGiveUpKeepOrder.tr;

  static const String _orderReleased = 'order_released';
  static String get orderReleased => _orderReleased.tr;

  static const String _orderDeliveryFailed = 'order_delivery_failed';
  static String get orderDeliveryFailed => _orderDeliveryFailed.tr;

  // --- Delivery to customer ---
  static const String _orderDeliveryToCustomerTitle =
      'order_delivery_to_customer_title';
  static String get orderDeliveryToCustomerTitle =>
      _orderDeliveryToCustomerTitle.tr;

  static const String _orderDeliveryStatusTop = 'order_delivery_status_top';
  static String get orderDeliveryStatusTop => _orderDeliveryStatusTop.tr;

  static const String _orderDeliveryStatusMain = 'order_delivery_status_main';
  static String get orderDeliveryStatusMain => _orderDeliveryStatusMain.tr;

  static const String _orderDeliveryStatusSubtitle =
      'order_delivery_status_subtitle';
  static String get orderDeliveryStatusSubtitle =>
      _orderDeliveryStatusSubtitle.tr;

  static const String _orderCustomerDetailsTitle =
      'order_customer_details_title';
  static String get orderCustomerDetailsTitle =>
      _orderCustomerDetailsTitle.tr;

  static const String _orderRouteToCustomerLabel =
      'order_route_to_customer_label';
  static String get orderRouteToCustomerLabel =>
      _orderRouteToCustomerLabel.tr;

  static const String _orderCallCustomerButton = 'order_call_customer_button';
  static String get orderCallCustomerButton => _orderCallCustomerButton.tr;

  static const String _orderCodCashLabel = 'order_cod_cash_label';
  static String get orderCodCashLabel => _orderCodCashLabel.tr;

  static const String _orderDeliveryFooterNote = 'order_delivery_footer_note';
  static String get orderDeliveryFooterNote => _orderDeliveryFooterNote.tr;

  // --- Validation ---
  static const String _fieldRequired = 'field_required';
  static String get fieldRequired => _fieldRequired.tr;

  static const String _invalidEmail = 'invalid_email';
  static String get invalidEmail => _invalidEmail.tr;

  static const String _invalidPhone = 'invalid_phone';
  static String get invalidPhone => _invalidPhone.tr;

  static const String _invalidName = 'invalid_name';
  static String get invalidName => _invalidName.tr;

  static const String _invalidNumbers = 'invalid_numbers';
  static String get invalidNumbers => _invalidNumbers.tr;

  static const String _passwordTooShort = 'password_too_short';
  static String get passwordTooShort => _passwordTooShort.tr;

  static const String _passwordsDoNotMatch = 'passwords_do_not_match';
  static String get passwordsDoNotMatch => _passwordsDoNotMatch.tr;

  static const String _profileMockName = 'profileMockName';
  static String get profileMockName => _profileMockName.tr;

  static const String _profileMockPhone = 'profileMockPhone';
  static String get profileMockPhone => _profileMockPhone.tr;

  // --- Help & support ---
  static const String _supportPhone = 'support_phone';
  static String get supportPhone => _supportPhone.tr;

  static const String _supportWhatsapp = 'support_whatsapp';
  static String get supportWhatsapp => _supportWhatsapp.tr;

  static const String _supportEmail = 'support_email';
  static String get supportEmail => _supportEmail.tr;

  static const String _supportWorkingHours = 'support_working_hours';
  static String get supportWorkingHours => _supportWorkingHours.tr;

  static const String _supportFaqsTitle = 'support_faqs_title';
  static String get supportFaqsTitle => _supportFaqsTitle.tr;

  static const String _supportNoFaqs = 'support_no_faqs';
  static String get supportNoFaqs => _supportNoFaqs.tr;

  /// Shown instead of a rating while the Driver has none.
  static const String _profileRatingNew = 'profileRatingNew';
  static String get profileRatingNew => _profileRatingNew.tr;

  static const String _profileVehiclePlate = 'profileVehiclePlate';
  static String profileVehiclePlate(String plate) =>
      _profileVehiclePlate.tr.replaceFirst('{plate}', plate);

  static const String _profileVehicleNoPlate = 'profileVehicleNoPlate';
  static String get profileVehicleNoPlate => _profileVehicleNoPlate.tr;

  static const String _profileVehicleUnassigned = 'profileVehicleUnassigned';
  static String get profileVehicleUnassigned => _profileVehicleUnassigned.tr;

  static const String _profileVehicleUnassignedHint =
      'profileVehicleUnassignedHint';
  static String get profileVehicleUnassignedHint =>
      _profileVehicleUnassignedHint.tr;

  static const String _profileVehicleSection = 'profileVehicleSection';
  static String get profileVehicleSection => _profileVehicleSection.tr;

  static const String _profileVehicleSubtitle = 'profileVehicleSubtitle';
  static String get profileVehicleSubtitle => _profileVehicleSubtitle.tr;

  static const String _profilePersonalData = 'profilePersonalData';
  static String get profilePersonalData => _profilePersonalData.tr;

  static const String _profilePersonalDataSubtitle = 'profilePersonalDataSubtitle';
  static String get profilePersonalDataSubtitle => _profilePersonalDataSubtitle.tr;

  static const String _profileWorkingHours = 'profileWorkingHours';
  static String get profileWorkingHours => _profileWorkingHours.tr;

  static const String _profileWorkingHoursSubtitle = 'profileWorkingHoursSubtitle';
  static String get profileWorkingHoursSubtitle => _profileWorkingHoursSubtitle.tr;

  static const String _profileNotifications = 'profileNotifications';
  static String get profileNotifications => _profileNotifications.tr;

  static const String _profileNotificationsSubtitle = 'profileNotificationsSubtitle';
  static String get profileNotificationsSubtitle => _profileNotificationsSubtitle.tr;

  static const String _selectLanguage = 'select_language';
  static String get selectLanguage => _selectLanguage.tr;

  static const String _profileThemeMode = 'profileThemeMode';
  static String get profileThemeMode => _profileThemeMode.tr;

  static const String _profileThemeModeSubtitle = 'profileThemeModeSubtitle';
  static String get profileThemeModeSubtitle => _profileThemeModeSubtitle.tr;

  static const String _profileSupport = 'profileSupport';
  static String get profileSupport => _profileSupport.tr;

  static const String _profileSupportSubtitle = 'profileSupportSubtitle';
  static String get profileSupportSubtitle => _profileSupportSubtitle.tr;

  static const String _profileLogout = 'profileLogout';
  static String get profileLogout => _profileLogout.tr;

  static const String _profileRatingLabel = 'profileRatingLabel';
  static String profileRatingLabel(String rating) =>
      _profileRatingLabel.tr.replaceFirst('{rating}', rating);

  static const String _profileEdit = 'profileEdit';
  static String get profileEdit => _profileEdit.tr;

  static const String _profileEditTitle = 'profileEditTitle';
  static String get profileEditTitle => _profileEditTitle.tr;

  static const String _profileUpdateSuccess = 'profileUpdateSuccess';
  static String get profileUpdateSuccess => _profileUpdateSuccess.tr;

  static const String _profileNewPasswordLabel = 'profileNewPasswordLabel';
  static String get profileNewPasswordLabel => _profileNewPasswordLabel.tr;

  static const String _profileNewPasswordHint = 'profileNewPasswordHint';
  static String get profileNewPasswordHint => _profileNewPasswordHint.tr;

  static const String _profileConfirmPasswordLabel =
      'profileConfirmPasswordLabel';
  static String get profileConfirmPasswordLabel =>
      _profileConfirmPasswordLabel.tr;

  static const String _profileConfirmPasswordHint =
      'profileConfirmPasswordHint';
  static String get profileConfirmPasswordHint =>
      _profileConfirmPasswordHint.tr;

  static const String _profileDriverAccount = 'profileDriverAccount';
  static String get profileDriverAccount => _profileDriverAccount.tr;

  static const String _profileVerified = 'profileVerified';
  static String get profileVerified => _profileVerified.tr;

  static const String _earningsSummary = 'earningsSummary';
  static String get earningsSummary => _earningsSummary.tr;

  static const String _earningsThisWeek = 'earningsThisWeek';
  static String get earningsThisWeek => _earningsThisWeek.tr;

  static const String _earningsCurrency = 'earningsCurrency';
  static String get earningsCurrency => _earningsCurrency.tr;

  static const String _earningsToday = 'earningsToday';
  static String get earningsToday => _earningsToday.tr;

  static const String _earningsTrips = 'earningsTrips';
  static String get earningsTrips => _earningsTrips.tr;

  static const String _earningsAcceptanceRate = 'earningsAcceptanceRate';
  static String get earningsAcceptanceRate => _earningsAcceptanceRate.tr;

  static const String _earningsPerformanceExcellent = 'earningsPerformanceExcellent';
  static String get earningsPerformanceExcellent => _earningsPerformanceExcellent.tr;

  static const String _earningsSilverTier = 'earningsSilverTier';
  static String get earningsSilverTier => _earningsSilverTier.tr;

  static const String _earningsGoldTierProgress = 'earningsGoldTierProgress';
  static String get earningsGoldTierProgress => _earningsGoldTierProgress.tr;

  static const String _earningsLastUpdated = 'earningsLastUpdated';
  static String get earningsLastUpdated => _earningsLastUpdated.tr;

  static const String _subscriptionsTitle = 'subscriptionsTitle';
  static String get subscriptionsTitle => _subscriptionsTitle.tr;

  static const String _subscriptionsActive = 'subscriptionsActive';
  static String get subscriptionsActive => _subscriptionsActive.tr;

  static const String _subscriptionsScheduled = 'subscriptionsScheduled';
  static String get subscriptionsScheduled => _subscriptionsScheduled.tr;

  static const String _subscriptionsExpired = 'subscriptionsExpired';
  static String get subscriptionsExpired => _subscriptionsExpired.tr;

  static const String _subscriptionsMinimumGuarantee = 'subscriptionsMinimumGuarantee';
  static String get subscriptionsMinimumGuarantee => _subscriptionsMinimumGuarantee.tr;

  static const String _subscriptionsWorkingHours = 'subscriptionsWorkingHours';
  static String get subscriptionsWorkingHours => _subscriptionsWorkingHours.tr;

  static const String _subscriptionsConfirmAttendance = 'subscriptionsConfirmAttendance';
  static String get subscriptionsConfirmAttendance => _subscriptionsConfirmAttendance.tr;

  static const String _subscriptionsMockTitle = 'subscriptionsMockTitle';
  static String get subscriptionsMockTitle => _subscriptionsMockTitle.tr;

  static const String _parcelStatusInDelivery = 'parcelStatusInDelivery';
  static String get parcelStatusInDelivery => _parcelStatusInDelivery.tr;

  static const String _parcelStatusLabel = 'parcelStatusLabel';
  static String get parcelStatusLabel => _parcelStatusLabel.tr;

  static const String _parcelStatusDescription = 'parcelStatusDescription';
  static String get parcelStatusDescription => _parcelStatusDescription.tr;

  static const String _parcelSourceTitle = 'parcelSourceTitle';
  static String get parcelSourceTitle => _parcelSourceTitle.tr;

  static const String _parcelSourceWarehouse = 'parcelSourceWarehouse';
  static String get parcelSourceWarehouse => _parcelSourceWarehouse.tr;

  static const String _parcelSourceDescription = 'parcelSourceDescription';
  static String get parcelSourceDescription => _parcelSourceDescription.tr;

  static const String _parcelReceived = 'parcelReceived';
  static String get parcelReceived => _parcelReceived.tr;

  static const String _parcelDetailsTitle = 'parcelDetailsTitle';
  static String get parcelDetailsTitle => _parcelDetailsTitle.tr;

  static const String _parcelVerifyIdentityBanner = 'parcelVerifyIdentityBanner';
  static String get parcelVerifyIdentityBanner => _parcelVerifyIdentityBanner.tr;

  static const String _parcelCustomerData = 'parcelCustomerData';
  static String get parcelCustomerData => _parcelCustomerData.tr;

  static const String _parcelTourTitle = 'parcelTourTitle';
  static String get parcelTourTitle => _parcelTourTitle.tr;

  static const String _parcelTourStatus = 'parcelTourStatus';
  static String get parcelTourStatus => _parcelTourStatus.tr;

  static const String _parcelsTodayTitle = 'parcelsTodayTitle';
  static String get parcelsTodayTitle => _parcelsTodayTitle.tr;

  static const String _parcelsDeliveryList = 'parcelsDeliveryList';
  static String get parcelsDeliveryList => _parcelsDeliveryList.tr;

  static const String _orderProofOfDelivery = 'orderProofOfDelivery';
  static String get orderProofOfDelivery => _orderProofOfDelivery.tr;

  static const String _orderMockStore = 'orderMockStore';
  static String get orderMockStore => _orderMockStore.tr;

  static const String _subMockPeriod = 'subMockPeriod';
  static String get subMockPeriod => _subMockPeriod.tr;

  static const String _subMockGuarantee = 'subMockGuarantee';
  static String get subMockGuarantee => _subMockGuarantee.tr;

  static const String _subMockHours = 'subMockHours';
  static String get subMockHours => _subMockHours.tr;

  static const String _parcelActionMaps = 'parcelActionMaps';
  static String get parcelActionMaps => _parcelActionMaps.tr;

  static const String _parcelActionCall = 'parcelActionCall';
  static String get parcelActionCall => _parcelActionCall.tr;

  static const String _parcelStatusPending = 'parcelStatusPending';
  static String get parcelStatusPending => _parcelStatusPending.tr;

  static const String _parcelActionStartTour = 'parcelActionStartTour';
  static String get parcelActionStartTour => _parcelActionStartTour.tr;

  static const String _orderReadyForDelivery = 'orderReadyForDelivery';
  static String get orderReadyForDelivery => _orderReadyForDelivery.tr;

  static const String _orderMockCODValue = 'orderMockCODValue';
  static String get orderMockCODValue => _orderMockCODValue.tr;

  static const String _orderIdTitle = 'orderIdTitle';
  static String orderIdTitle(String orderId) =>
      _orderIdTitle.tr.replaceFirst('{orderId}', orderId);

  static const String _orderAltConfirmTitle = 'orderAltConfirmTitle';
  static String get orderAltConfirmTitle => _orderAltConfirmTitle.tr;

  static const String _orderAltConfirmSubtitle = 'orderAltConfirmSubtitle';
  static String get orderAltConfirmSubtitle => _orderAltConfirmSubtitle.tr;

  static const String _orderAltConfirmButton = 'orderAltConfirmButton';
  static String get orderAltConfirmButton => _orderAltConfirmButton.tr;

  static const String _orderMockCustomer = 'orderMockCustomer';
  static String get orderMockCustomer => _orderMockCustomer.tr;

  static const String _orderMockCODAmount = 'orderMockCODAmount';
  static String get orderMockCODAmount => _orderMockCODAmount.tr;

  static const String _orderPODEnterCode = 'orderPODEnterCode';
  static String get orderPODEnterCode => _orderPODEnterCode.tr;

  static const String _orderPODCodeHint = 'orderPODCodeHint';
  static String get orderPODCodeHint => _orderPODCodeHint.tr;

  static const String _orderPODConfirm = 'orderPODConfirm';
  static String get orderPODConfirm => _orderPODConfirm.tr;

  static const String _orderPODWarning = 'orderPODWarning';
  static String get orderPODWarning => _orderPODWarning.tr;

  static const String _orderMockAddressLong = 'orderMockAddressLong';
  static String get orderMockAddressLong => _orderMockAddressLong.tr;

  static const String _orderMockDistrict = 'orderMockDistrict';
  static String get orderMockDistrict => _orderMockDistrict.tr;

  static const String _orderMockPackageDesc = 'orderMockPackageDesc';
  static String get orderMockPackageDesc => _orderMockPackageDesc.tr;

  static const String _orderMockDate = 'orderMockDate';
  static String get orderMockDate => _orderMockDate.tr;

  static const String _orderMockEarnings = 'orderMockEarnings';
  static String get orderMockEarnings => _orderMockEarnings.tr;

  static const String _orderMockDistance1 = 'orderMockDistance1';
  static String get orderMockDistance1 => _orderMockDistance1.tr;

  static const String _orderMockETA = 'orderMockETA';
  static String get orderMockETA => _orderMockETA.tr;

  static const String _orderMockDistance2 = 'orderMockDistance2';
  static String get orderMockDistance2 => _orderMockDistance2.tr;

  static const String _orderMockRestaurantDistrict = 'orderMockRestaurantDistrict';
  static String get orderMockRestaurantDistrict => _orderMockRestaurantDistrict.tr;

  static const String _orderMockDestination = 'orderMockDestination';
  static String get orderMockDestination => _orderMockDestination.tr;

  static const String _orderMockCustomerInitial = 'orderMockCustomerInitial';
  static String get orderMockCustomerInitial => _orderMockCustomerInitial.tr;

  static const String _orderMockFullAddress = 'orderMockFullAddress';
  static String get orderMockFullAddress => _orderMockFullAddress.tr;

  static const String _earningsFeePrefix = 'earningsFeePrefix';
  static String get earningsFeePrefix => _earningsFeePrefix.tr;

  static const String _earningsFeeSuffix = 'earningsFeeSuffix';
  static String get earningsFeeSuffix => _earningsFeeSuffix.tr;

  static const String _earningsTripsLabel = 'earningsTripsLabel';
  static String get earningsTripsLabel => _earningsTripsLabel.tr;

  static const String _homeMockDriverName = 'homeMockDriverName';
  static String get homeMockDriverName => _homeMockDriverName.tr;

  static const String _homeMockIncentives = 'homeMockIncentives';
  static String get homeMockIncentives => _homeMockIncentives.tr;

  static const String _homeMockCashTotal = 'homeMockCashTotal';
  static String get homeMockCashTotal => _homeMockCashTotal.tr;

  static const String _earningsCollectedCashLabel = 'earningsCollectedCashLabel';
  static String get earningsCollectedCashLabel => _earningsCollectedCashLabel.tr;

  static const String _earningsEarnedIncentivesLabel = 'earningsEarnedIncentivesLabel';
  static String get earningsEarnedIncentivesLabel => _earningsEarnedIncentivesLabel.tr;

  static const String _earningsDueToAdminLabel = 'earningsDueToAdminLabel';
  static String get earningsDueToAdminLabel => _earningsDueToAdminLabel.tr;

  static const String _earningsProgressLabel = 'earningsProgressLabel';
  static String get earningsProgressLabel => _earningsProgressLabel.tr;

  static const String _earningsActionSubmit = 'earningsActionSubmit';
  static String get earningsActionSubmit => _earningsActionSubmit.tr;

  static const String _authAppLogoName = 'authAppLogoName';
  static String get authAppLogoName => _authAppLogoName.tr;

  // --- Smart Empty State ---
  static const String _emptyStateOfflineTitle = 'empty_state_offline_title';
  static String get emptyStateOfflineTitle => _emptyStateOfflineTitle.tr;

  static const String _emptyStateOfflineSubtitle = 'empty_state_offline_subtitle';
  static String get emptyStateOfflineSubtitle => _emptyStateOfflineSubtitle.tr;

  static const String _emptyStateOnlineTitle = 'empty_state_online_title';
  static String get emptyStateOnlineTitle => _emptyStateOnlineTitle.tr;

  static const String _emptyStateGoOnlineButton = 'empty_state_go_online_button';
  static String get emptyStateGoOnlineButton => _emptyStateGoOnlineButton.tr;
  static const String _orderCurrentWorkTitle = 'order_current_work_title';
  static String get orderCurrentWorkTitle => _orderCurrentWorkTitle.tr;

  static const String _orderNoActiveWork = 'order_no_active_work';
  static String get orderNoActiveWork => _orderNoActiveWork.tr;

  static const String _orderNoActiveWorkSubtitle =
      'order_no_active_work_subtitle';
  static String get orderNoActiveWorkSubtitle =>
      _orderNoActiveWorkSubtitle.tr;

  static const String _orderStatusDriverAccepted =
      'order_status_driver_accepted';
  static String get orderStatusDriverAccepted =>
      _orderStatusDriverAccepted.tr;

  static const String _orderStatusPickedUp = 'order_status_picked_up';
  static String get orderStatusPickedUp => _orderStatusPickedUp.tr;

  static const String _orderStatusOutForDelivery =
      'order_status_out_for_delivery';
  static String get orderStatusOutForDelivery =>
      _orderStatusOutForDelivery.tr;

  static const String _orderPaymentPrepaid = 'order_payment_prepaid';
  static String get orderPaymentPrepaid => _orderPaymentPrepaid.tr;

  static const String _orderNoteLabel = 'order_note_label';
  static String get orderNoteLabel => _orderNoteLabel.tr;

  static const String _orderContinueToCustomerButton =
      'order_continue_to_customer_button';
  static String get orderContinueToCustomerButton =>
      _orderContinueToCustomerButton.tr;

  static const String _orderAmount = 'order_amount';

  /// [amount] is a number or an API decimal string ("125.00").
  static String orderAmount(Object amount) =>
      _orderAmount.tr.replaceFirst('{amount}', '$amount');

  // --- API errors ---
  static const String _errorDriverNotApproved = 'error_driver_not_approved';
  static String get errorDriverNotApproved => _errorDriverNotApproved.tr;

  // --- Home: availability & stats ---
  static const String _homeStatusOffline = 'home_status_offline';
  static String get homeStatusOffline => _homeStatusOffline.tr;

  static const String _homeStatusUnavailable = 'home_status_unavailable';
  static String get homeStatusUnavailable => _homeStatusUnavailable.tr;

  static const String _homeStopButton = 'home_stop_button';
  static String get homeStopButton => _homeStopButton.tr;

  static const String _homeStatCompletedLabel = 'home_stat_completed_label';
  static String get homeStatCompletedLabel => _homeStatCompletedLabel.tr;

  static const String _homeStatCodCollectionsLabel =
      'home_stat_cod_collections_label';
  static String get homeStatCodCollectionsLabel =>
      _homeStatCodCollectionsLabel.tr;

  static const String _homeStatNextRewardLabel = 'home_stat_next_reward_label';
  static String get homeStatNextRewardLabel => _homeStatNextRewardLabel.tr;

  // --- Incoming offer ---
  static const String _orderPaymentLabel = 'order_payment_label';
  static String get orderPaymentLabel => _orderPaymentLabel.tr;

  static const String _orderPaymentCod = 'order_payment_cod';
  static String get orderPaymentCod => _orderPaymentCod.tr;

  static const String _orderOfferExpiresIn = 'order_offer_expires_in';
  static String orderOfferExpiresIn(int seconds) =>
      _orderOfferExpiresIn.tr.replaceFirst('{seconds}', '$seconds');

  static const String _orderOfferUnavailable = 'order_offer_unavailable';
  static String get orderOfferUnavailable => _orderOfferUnavailable.tr;

  static const String _orderCancelledByCustomer =
      'order_cancelled_by_customer';
  static String get orderCancelledByCustomer => _orderCancelledByCustomer.tr;

  static const String _orderClosedRemotely = 'order_closed_remotely';
  static String get orderClosedRemotely => _orderClosedRemotely.tr;

  static const String _orderOtpIncorrect = 'order_otp_incorrect';
  static String get orderOtpIncorrect => _orderOtpIncorrect.tr;

  static const String _orderOfferExpired = 'order_offer_expired';
  static String get orderOfferExpired => _orderOfferExpired.tr;

  static const String _orderOfferTitle = 'order_offer_title';
  static String get orderOfferTitle => _orderOfferTitle.tr;

  static const String _orderToCollectLabel = 'order_to_collect_label';
  static String get orderToCollectLabel => _orderToCollectLabel.tr;

  static const String _orderDistanceKm = 'order_distance_km';
  static String orderDistanceKm(String value) =>
      _orderDistanceKm.tr.replaceFirst('{value}', value);

  static const String _orderDistanceMeters = 'order_distance_m';
  static String orderDistanceMeters(int value) =>
      _orderDistanceMeters.tr.replaceFirst('{value}', '$value');

  // --- Delivery lifecycle ---
  static const String _orderStartDeliveryButton = 'order_start_delivery_button';
  static String get orderStartDeliveryButton => _orderStartDeliveryButton.tr;

  static const String _orderEnterDeliveryCodeButton =
      'order_enter_delivery_code_button';
  static String get orderEnterDeliveryCodeButton =>
      _orderEnterDeliveryCodeButton.tr;

  static const String _orderDeliveryCompleted = 'order_delivery_completed';
  static String get orderDeliveryCompleted => _orderDeliveryCompleted.tr;

  static const String _orderOtpIncomplete = 'order_otp_incomplete';
  static String get orderOtpIncomplete => _orderOtpIncomplete.tr;

  static const String _orderCodToCollect = 'order_cod_to_collect';
  static String orderCodToCollect(String amount) =>
      _orderCodToCollect.tr.replaceFirst('{amount}', amount);

  static const String _orderStatusDelivered = 'order_status_delivered';
  static String get orderStatusDelivered => _orderStatusDelivered.tr;

  // --- Device location ---
  static const String _locationPermissionDenied = 'location_permission_denied';
  static String get locationPermissionDenied => _locationPermissionDenied.tr;

  static const String _locationPermissionDeniedForever =
      'location_permission_denied_forever';
  static String get locationPermissionDeniedForever =>
      _locationPermissionDeniedForever.tr;

  static const String _locationServiceDisabled = 'location_service_disabled';
  static String get locationServiceDisabled => _locationServiceDisabled.tr;

  static const String _locationUnavailable = 'location_unavailable';
  static String get locationUnavailable => _locationUnavailable.tr;

  static const String _locationActionAllow = 'location_action_allow';
  static String get locationActionAllow => _locationActionAllow.tr;

  static const String _locationActionOpenSettings =
      'location_action_open_settings';
  static String get locationActionOpenSettings =>
      _locationActionOpenSettings.tr;

  static const String _locationActionTurnOn = 'location_action_turn_on';
  static String get locationActionTurnOn => _locationActionTurnOn.tr;

  // --- Background location service (Android notification) ---
  static const String _locationServiceNotificationTitle =
      'location_service_notification_title';
  static String get locationServiceNotificationTitle =>
      _locationServiceNotificationTitle.tr;

  static const String _locationServiceNotificationText =
      'location_service_notification_text';
  static String get locationServiceNotificationText =>
      _locationServiceNotificationText.tr;

  static const String _locationServiceChannelName =
      'location_service_channel_name';
  static String get locationServiceChannelName =>
      _locationServiceChannelName.tr;

  // --- Parcels ---
  static const String _parcelsCount = 'parcels_count';
  static String parcelsCount(int count) =>
      _parcelsCount.tr.replaceFirst('{count}', '$count');

  static const String _parcelTourInProgress = 'parcel_tour_in_progress';
  static String parcelTourInProgress(int count) =>
      _parcelTourInProgress.tr.replaceFirst('{count}', '$count');

  static const String _parcelsEmpty = 'parcels_empty';
  static String get parcelsEmpty => _parcelsEmpty.tr;

  static const String _parcelStation = 'parcel_station';
  static String parcelStation(int number) =>
      _parcelStation.tr.replaceFirst('{number}', '$number');

  static const String _parcelStatusDelivered = 'parcel_status_delivered';
  static String get parcelStatusDelivered => _parcelStatusDelivered.tr;

  static const String _parcelSourceFrom = 'parcel_source_from';
  static String parcelSourceFrom(String company) =>
      _parcelSourceFrom.tr.replaceFirst('{company}', company);

  static const String _parcelCustomerNotes = 'parcel_customer_notes';
  static String parcelCustomerNotes(String notes) =>
      _parcelCustomerNotes.tr.replaceFirst('{notes}', notes);

  static const String _parcelActionStartDelivery =
      'parcel_action_start_delivery';
  static String get parcelActionStartDelivery =>
      _parcelActionStartDelivery.tr;

  static const String _parcelActionComplete = 'parcel_action_complete';
  static String get parcelActionComplete => _parcelActionComplete.tr;

  static const String _parcelActionContinueTour = 'parcel_action_continue_tour';
  static String get parcelActionContinueTour => _parcelActionContinueTour.tr;

  static const String _parcelDeliveryStarted = 'parcel_delivery_started';
  static String get parcelDeliveryStarted => _parcelDeliveryStarted.tr;

  static const String _parcelStatusFailedDelivery =
      'parcel_status_failed_delivery';
  static String get parcelStatusFailedDelivery =>
      _parcelStatusFailedDelivery.tr;

  static const String _parcelStatusReturned = 'parcel_status_returned';
  static String get parcelStatusReturned => _parcelStatusReturned.tr;

  static const String _parcelReturnNote = 'parcel_return_note';
  static String get parcelReturnNote => _parcelReturnNote.tr;

  static const String _parcelActionReturnToWarehouse =
      'parcel_action_return_to_warehouse';
  static String get parcelActionReturnToWarehouse =>
      _parcelActionReturnToWarehouse.tr;

  static const String _parcelActionRetryDelivery =
      'parcel_action_retry_delivery';
  static String get parcelActionRetryDelivery =>
      _parcelActionRetryDelivery.tr;

  static const String _parcelReturnedToWarehouse =
      'parcel_returned_to_warehouse';
  static String get parcelReturnedToWarehouse => _parcelReturnedToWarehouse.tr;

  static const String _parcelDeliveryCompleted = 'parcel_delivery_completed';
  static String get parcelDeliveryCompleted => _parcelDeliveryCompleted.tr;

  static const String _parcelReadyForHandover = 'parcel_ready_for_handover';
  static String get parcelReadyForHandover => _parcelReadyForHandover.tr;

  static const String _parcelCodConfirmLabel = 'parcel_cod_confirm_label';
  static String parcelCodConfirmLabel(String amount) =>
      _parcelCodConfirmLabel.tr.replaceFirst('{amount}', amount);

  static const String _parcelCodConfirmRequired = 'parcel_cod_confirm_required';
  static String get parcelCodConfirmRequired => _parcelCodConfirmRequired.tr;

  static const String _parcelNewAssignedTitle = 'parcel_new_assigned_title';
  static String get parcelNewAssignedTitle => _parcelNewAssignedTitle.tr;

  static const String _parcelNewAssignedMany = 'parcel_new_assigned_many';
  static String parcelNewAssignedMany(int count) =>
      _parcelNewAssignedMany.tr.replaceFirst('{count}', '$count');

  static const String _parcelNewAssignedView = 'parcel_new_assigned_view';
  static String get parcelNewAssignedView => _parcelNewAssignedView.tr;

  static const String _parcelNewAssignedLater = 'parcel_new_assigned_later';
  static String get parcelNewAssignedLater => _parcelNewAssignedLater.tr;

  // --- C2C (house-to-house) parcels ---
  static const String _c2cSegment = 'c2c_segment';
  static String get c2cSegment => _c2cSegment.tr;

  static const String _warehouseSegment = 'warehouse_segment';
  static String get warehouseSegment => _warehouseSegment.tr;

  static const String _c2cOffersTitle = 'c2c_offers_title';
  static String get c2cOffersTitle => _c2cOffersTitle.tr;

  static const String _c2cJobsTitle = 'c2c_jobs_title';
  static String get c2cJobsTitle => _c2cJobsTitle.tr;

  static const String _c2cBoardEmpty = 'c2c_board_empty';
  static String get c2cBoardEmpty => _c2cBoardEmpty.tr;

  static const String _c2cAreaUnknown = 'c2c_area_unknown';
  static String get c2cAreaUnknown => _c2cAreaUnknown.tr;

  static const String _c2cOfferCoarseNote = 'c2c_offer_coarse_note';
  static String get c2cOfferCoarseNote => _c2cOfferCoarseNote.tr;

  static const String _c2cOfferExpires = 'c2c_offer_expires';
  static String c2cOfferExpires(String time) =>
      _c2cOfferExpires.tr.replaceFirst('{time}', time);

  static const String _c2cActionAccept = 'c2c_action_accept';
  static String get c2cActionAccept => _c2cActionAccept.tr;

  static const String _c2cActionArrivePickup = 'c2c_action_arrive_pickup';
  static String get c2cActionArrivePickup => _c2cActionArrivePickup.tr;

  static const String _c2cActionPickup = 'c2c_action_pickup';
  static String get c2cActionPickup => _c2cActionPickup.tr;

  static const String _c2cActionOutForDelivery = 'c2c_action_out_for_delivery';
  static String get c2cActionOutForDelivery => _c2cActionOutForDelivery.tr;

  static const String _c2cActionComplete = 'c2c_action_complete';
  static String get c2cActionComplete => _c2cActionComplete.tr;

  static const String _c2cStatusAssigned = 'c2c_status_assigned';
  static String get c2cStatusAssigned => _c2cStatusAssigned.tr;

  static const String _c2cStatusAccepted = 'c2c_status_accepted';
  static String get c2cStatusAccepted => _c2cStatusAccepted.tr;

  static const String _c2cStatusAtPickup = 'c2c_status_at_pickup';
  static String get c2cStatusAtPickup => _c2cStatusAtPickup.tr;

  static const String _c2cStatusFailed = 'c2c_status_failed';
  static String get c2cStatusFailed => _c2cStatusFailed.tr;

  static const String _c2cStatusReturning = 'c2c_status_returning';
  static String get c2cStatusReturning => _c2cStatusReturning.tr;

  static const String _c2cStatusReturned = 'c2c_status_returned';
  static String get c2cStatusReturned => _c2cStatusReturned.tr;

  static const String _c2cPickupTitle = 'c2c_pickup_title';
  static String get c2cPickupTitle => _c2cPickupTitle.tr;

  static const String _c2cDropoffTitle = 'c2c_dropoff_title';
  static String get c2cDropoffTitle => _c2cDropoffTitle.tr;

  static const String _c2cParcelInfo = 'c2c_parcel_info';
  static String get c2cParcelInfo => _c2cParcelInfo.tr;

  static const String _c2cFragile = 'c2c_fragile';
  static String get c2cFragile => _c2cFragile.tr;

  static const String _c2cWeight = 'c2c_weight';
  static String c2cWeight(String weight) =>
      _c2cWeight.tr.replaceFirst('{weight}', weight);

  static const String _c2cInstructions = 'c2c_instructions';
  static String c2cInstructions(String text) =>
      _c2cInstructions.tr.replaceFirst('{text}', text);

  static const String _c2cOtpTitle = 'c2c_otp_title';
  static String get c2cOtpTitle => _c2cOtpTitle.tr;

  static const String _c2cOtpHint = 'c2c_otp_hint';
  static String get c2cOtpHint => _c2cOtpHint.tr;

  static const String _c2cCompleteConfirm = 'c2c_complete_confirm';
  static String get c2cCompleteConfirm => _c2cCompleteConfirm.tr;

  static const String _c2cJobEnded = 'c2c_job_ended';
  static String get c2cJobEnded => _c2cJobEnded.tr;

  static const String _c2cAccepted = 'c2c_accepted';
  static String get c2cAccepted => _c2cAccepted.tr;

  static const String _c2cStepDone = 'c2c_step_done';
  static String get c2cStepDone => _c2cStepDone.tr;

  static const String _c2cNewOfferTitle = 'c2c_new_offer_title';
  static String get c2cNewOfferTitle => _c2cNewOfferTitle.tr;

  static const String _c2cNewOfferMany = 'c2c_new_offer_many';
  static String c2cNewOfferMany(int count) =>
      _c2cNewOfferMany.tr.replaceFirst('{count}', '$count');

  static const String _c2cOfferMore = 'c2c_offer_more';
  static String c2cOfferMore(int count) =>
      _c2cOfferMore.tr.replaceFirst('{count}', '$count');

  static const String _c2cTotalFee = 'c2c_total_fee';
  static String get c2cTotalFee => _c2cTotalFee.tr;

  static const String _c2cOfferRejected = 'c2c_offer_rejected';
  static String get c2cOfferRejected => _c2cOfferRejected.tr;

  static const String _c2cBuilding = 'c2c_building';
  static String c2cBuilding(String value) =>
      _c2cBuilding.tr.replaceFirst('{value}', value);

  static const String _c2cFloor = 'c2c_floor';
  static String c2cFloor(String value) =>
      _c2cFloor.tr.replaceFirst('{value}', value);

  static const String _c2cApartment = 'c2c_apartment';
  static String c2cApartment(String value) =>
      _c2cApartment.tr.replaceFirst('{value}', value);

  static const String _c2cReturnNote = 'c2c_return_note';
  static String get c2cReturnNote => _c2cReturnNote.tr;

  static const String _c2cActionCompleteReturn = 'c2c_action_complete_return';
  static String get c2cActionCompleteReturn => _c2cActionCompleteReturn.tr;

  static const String _c2cReturnOtpTitle = 'c2c_return_otp_title';
  static String get c2cReturnOtpTitle => _c2cReturnOtpTitle.tr;

  static const String _c2cReturnOtpHint = 'c2c_return_otp_hint';
  static String get c2cReturnOtpHint => _c2cReturnOtpHint.tr;

  static const String _c2cReturnCompleted = 'c2c_return_completed';
  static String get c2cReturnCompleted => _c2cReturnCompleted.tr;

  // --- Work history ---
  static const String _workHistoryTitle = 'work_history_title';
  static String get workHistoryTitle => _workHistoryTitle.tr;

  static const String _workHistorySubtitle = 'work_history_subtitle';
  static String get workHistorySubtitle => _workHistorySubtitle.tr;

  static const String _workHistoryCurrent = 'work_history_current';
  static String get workHistoryCurrent => _workHistoryCurrent.tr;

  static const String _workHistoryPrevious = 'work_history_previous';
  static String get workHistoryPrevious => _workHistoryPrevious.tr;

  static const String _workHistoryOrdersTab = 'work_history_orders_tab';
  static String workHistoryOrdersTab(int count) =>
      _workHistoryOrdersTab.tr.replaceFirst('{count}', '$count');

  static const String _workHistoryParcelsTab = 'work_history_parcels_tab';
  static String workHistoryParcelsTab(int count) =>
      _workHistoryParcelsTab.tr.replaceFirst('{count}', '$count');

  static const String _workHistoryOrderLabel = 'work_history_order_label';
  static String workHistoryOrderLabel(int id) =>
      _workHistoryOrderLabel.tr.replaceFirst('{id}', '$id');

  static const String _workHistoryEmpty = 'work_history_empty';
  static String get workHistoryEmpty => _workHistoryEmpty.tr;

  static const String _workHistoryStatusAccepted = 'work_history_status_accepted';
  static String get workHistoryStatusAccepted => _workHistoryStatusAccepted.tr;

  static const String _workHistoryStatusPickedUp =
      'work_history_status_picked_up';
  static String get workHistoryStatusPickedUp => _workHistoryStatusPickedUp.tr;

  static const String _workHistoryStatusOutForDelivery =
      'work_history_status_out_for_delivery';
  static String get workHistoryStatusOutForDelivery =>
      _workHistoryStatusOutForDelivery.tr;

  static const String _workHistoryStatusDelivered =
      'work_history_status_delivered';
  static String get workHistoryStatusDelivered =>
      _workHistoryStatusDelivered.tr;

  static const String _workHistoryStatusCancelled =
      'work_history_status_cancelled';
  static String get workHistoryStatusCancelled =>
      _workHistoryStatusCancelled.tr;

  // --- Earnings ---
  static const String _earningsCompletedDeliveries =
      'earnings_completed_deliveries';
  static String get earningsCompletedDeliveries =>
      _earningsCompletedDeliveries.tr;

  static const String _earningsAwardsCount = 'earnings_awards_count';
  static String earningsAwardsCount(int count) =>
      _earningsAwardsCount.tr.replaceFirst('{count}', '$count');

  static const String _earningsIncentiveRateLabel =
      'earnings_incentive_rate_label';
  static String earningsIncentiveRateLabel(String count) =>
      _earningsIncentiveRateLabel.tr.replaceFirst('{count}', count);

  static const String _earningsRemainingDeliveries =
      'earnings_remaining_deliveries';
  static String earningsRemainingDeliveries(int count) =>
      _earningsRemainingDeliveries.tr.replaceFirst('{count}', '$count');

  static const String _earningsIncentiveRule = 'earnings_incentive_rule';
  static String earningsIncentiveRule(String count, String amount) =>
      _earningsIncentiveRule.tr
          .replaceFirst('{count}', count)
          .replaceFirst('{amount}', amount);

  static const String _earningsSettlementManual = 'earnings_settlement_manual';
  static String get earningsSettlementManual => _earningsSettlementManual.tr;

  // --- Pharmacy orders ---
  static const String _pharmacyOrderTitle = 'pharmacy_order_title';
  static String get pharmacyOrderTitle => _pharmacyOrderTitle.tr;

  static const String _pharmacyRequestLabel = 'pharmacy_request_label';
  static String get pharmacyRequestLabel => _pharmacyRequestLabel.tr;

  static const String _pharmacyNameLabel = 'pharmacy_name_label';
  static String get pharmacyNameLabel => _pharmacyNameLabel.tr;

  static const String _pharmacyNearest = 'pharmacy_nearest';
  static String get pharmacyNearest => _pharmacyNearest.tr;

  static const String _pharmacyPrescriptionLabel = 'pharmacy_prescription_label';
  static String get pharmacyPrescriptionLabel => _pharmacyPrescriptionLabel.tr;

  static const String _pharmacyCodNote = 'pharmacy_cod_note';
  static String get pharmacyCodNote => _pharmacyCodNote.tr;

  static const String _pharmacyMapNote = 'pharmacy_map_note';
  static String get pharmacyMapNote => _pharmacyMapNote.tr;

  static const String _pharmacyFindButton = 'pharmacy_find_button';
  static String get pharmacyFindButton => _pharmacyFindButton.tr;

  static const String _pharmacySearchWord = 'pharmacy_search_word';
  static String get pharmacySearchWord => _pharmacySearchWord.tr;

  static const String _pharmacyVerifyItems = 'pharmacy_verify_items';
  static String get pharmacyVerifyItems => _pharmacyVerifyItems.tr;

  static const String _pharmacyVerifyInvoice = 'pharmacy_verify_invoice';
  static String get pharmacyVerifyInvoice => _pharmacyVerifyInvoice.tr;

  static const String _pharmacyDeliveryFee = 'pharmacy_delivery_fee';
  static String pharmacyDeliveryFee(String amount) =>
      _pharmacyDeliveryFee.tr.replaceFirst('{amount}', amount);
}
