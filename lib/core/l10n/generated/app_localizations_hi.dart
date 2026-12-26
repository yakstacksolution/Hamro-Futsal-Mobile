// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get aboutApp => 'ऐप के बारे में';

  @override
  String get aboutThisCourt => 'इस कोर्ट के बारे में';

  @override
  String get accept => 'स्वीकार करें';

  @override
  String get acceptBooking => 'बुकिंग स्वीकार करें';

  @override
  String get rejectBooking => 'बुकिंग अस्वीकार करें';

  @override
  String get acceptBookingConfirmation =>
      'इस बुकिंग को स्वीकार करने के लिए सत्यापित भुगतान राशि की पुष्टि करें।';

  @override
  String get approvePaymentProofConfirmation =>
      'वास्तव में प्राप्त राशि की पुष्टि करें और चाहें तो टिप्पणी जोड़ें।';

  @override
  String get rejectBookingConfirmation =>
      'इस भुगतान को अस्वीकार करने का कारण जोड़ें (वैकल्पिक)।';

  @override
  String get actualAmount => 'वास्तविक राशि';

  @override
  String get verifiedAmount => 'सत्यापित राशि';

  @override
  String get verifiedVenue => 'सत्यापित वेन्यू';

  @override
  String get paymentNote => 'भुगतान नोट';

  @override
  String get rejectionReason => 'कारण';

  @override
  String get enterValidAmount => 'मान्य राशि दर्ज करें';

  @override
  String get bookingConfirmedToCompleted =>
      'बुकिंग की स्थिति कन्फर्म्ड से कम्प्लीटेड में बदल दी गई।';

  @override
  String get couldNotCompleteBooking =>
      'बुकिंग पूरी नहीं हो सकी। कृपया फिर से कोशिश करें।';

  @override
  String get bookingAcceptedSuccessfully => 'बुकिंग सफलतापूर्वक स्वीकार की गई।';

  @override
  String get bookingRejectedSuccessfully =>
      'बुकिंग सफलतापूर्वक अस्वीकार की गई।';

  @override
  String get couldNotAcceptBooking => 'बुकिंग स्वीकार नहीं हो सकी।';

  @override
  String get couldNotRejectBooking => 'बुकिंग अस्वीकार नहीं हो सकी।';

  @override
  String get paymentVerifiedSuccessfully => 'भुगतान सफलतापूर्वक सत्यापित हुआ।';

  @override
  String get paymentRejectedSuccessfully =>
      'भुगतान सफलतापूर्वक अस्वीकार किया गया।';

  @override
  String get couldNotVerifyPayment => 'भुगतान सत्यापित नहीं हो सका।';

  @override
  String get couldNotRejectPayment => 'भुगतान अस्वीकार नहीं हो सका।';

  @override
  String get noPaymentToVerify =>
      'इस बुकिंग में सत्यापित करने के लिए कोई भुगतान नहीं है।';

  @override
  String get acceptWithin => 'बंद होने में समय';

  @override
  String get approvePayment => 'भुगतान स्वीकृत करें';

  @override
  String get createYourTeamFirst => 'पहले अपनी टीम बनाएं';

  @override
  String get matchConfirmed => 'मैच कन्फर्म हो गया';

  @override
  String get rejectPayment => 'भुगतान अस्वीकार करें';

  @override
  String get preferredVenue => 'वेन्यू चुनें';

  @override
  String get rejectionReasonHint =>
      'यह प्रमाण अमान्य क्यों है? (जैसे: गलत राशि)';

  @override
  String get search => 'खोजें';

  @override
  String get searchVenueToCheckSlots => 'स्लॉट देखने के लिए वेन्यू खोजें';

  @override
  String get totalCourtFeeRs => 'कुल कोर्ट शुल्क (Rs)';

  @override
  String get youNeedATeamToChallengeOpponents =>
      'विरोधियों को चुनौती देने के लिए आपकी टीम होनी चाहिए। पहले खिलाड़ियों के साथ अपनी टीम बनाएं।';

  @override
  String get finalPricingConfirmedByServer =>
      'अंतिम कीमत सर्वर द्वारा कन्फर्म की जाती है।';

  @override
  String get requestExpiredMessage =>
      'यह मैच बंद है। जुड़ने का समय खत्म हो गया।';

  @override
  String get invitationNoLongerAvailable => 'यह निमंत्रण अब उपलब्ध नहीं है।';

  @override
  String get requestJustAcceptedByAnotherTeam =>
      'यह अनुरोध अभी-अभी किसी दूसरी टीम ने स्वीकार कर लिया।';

  @override
  String get submitAndAccept => 'सबमिट करें और स्वीकार करें';

  @override
  String get whichTeamWillPlay => 'कौन सी टीम खेलेगी?';

  @override
  String get yourTeamShare => 'आपकी टीम का हिस्सा';

  @override
  String get account => 'खाता';

  @override
  String get accountStatement => 'स्टेटमेंट';

  @override
  String get reference => 'संदर्भ';

  @override
  String get bookedOn => 'बुक करने की तारीख';

  @override
  String get bookedBy => 'बुक करने वाला';

  @override
  String get selectClosureDate => 'कृपया सही तारीख चुनें।';

  @override
  String get selectClosureStartAndEnd => 'शुरू और समाप्ति समय चुनें।';

  @override
  String get closureEndAfterStart => 'समाप्ति समय शुरू समय के बाद होना चाहिए।';

  @override
  String get loadingBookings => 'बुकिंग लोड हो रही हैं…';

  @override
  String get each => 'प्रत्येक';

  @override
  String get unknownPlayer => 'अज्ञात खिलाड़ी';

  @override
  String get futsalCourt => 'फुटसल कोर्ट';

  @override
  String get customerBooking => 'ग्राहक बुकिंग';

  @override
  String get futsalBooking => 'फुटसल बुकिंग';

  @override
  String get commissionPaid => 'भुगतान किया गया कमीशन';

  @override
  String get requestSettlement => 'सेटलमेंट का अनुरोध करें';

  @override
  String get settlementNoteHint => 'बैंक / वॉलेट विवरण, टिप्पणी…';

  @override
  String get settlementRequestSubmitted =>
      'सेटलमेंट अनुरोध स्वीकृति के लिए Hamro Futsal को भेजा गया।';

  @override
  String get settlementAwaitingApproval =>
      'एक सेटलमेंट पहले से ही स्वीकृति की प्रतीक्षा में है।';

  @override
  String get totalSettled => 'पक्के मैच';

  @override
  String get active => 'सक्रिय';

  @override
  String get courtStatus => 'कोर्ट की स्थिति';

  @override
  String get inactiveCourtsAreHiddenFromPlayers =>
      'निष्क्रिय कोर्ट खिलाड़ियों को नहीं दिखते।';

  @override
  String get addANewItemToYourRentalInventory =>
      'अपनी किराये की इन्वेंटरी में नया आइटम जोड़ें।';

  @override
  String get addARemarkInvoiceRefEtc => 'टिप्पणी, इनवॉइस नंबर आदि जोड़ें';

  @override
  String get addCourt => 'कोर्ट जोड़ें';

  @override
  String get addDate => 'तारीख जोड़ें';

  @override
  String get addEquipment => 'उपकरण जोड़ें';

  @override
  String get addFirstCourt => 'पहला कोर्ट जोड़ें';

  @override
  String get addFutsalCourt => 'फुटसल कोर्ट जोड़ें';

  @override
  String get addImagesOrFilesToYourLibrary =>
      'अपनी लाइब्रेरी में इमेज या फ़ाइलें जोड़ें।';

  @override
  String get addMedia => 'मीडिया जोड़ें';

  @override
  String get addMembers => 'सदस्य जोड़ें';

  @override
  String get addMembersTitle => 'सदस्य जोड़ें';

  @override
  String get addNewCourt => 'नया कोर्ट जोड़ें';

  @override
  String get addPlayersWithTheirPositionGoalkeeperDefenderMid3034fc58 =>
      'खिलाड़ियों को उनकी पोज़िशन के साथ जोड़ें — गोलकीपर, डिफेंडर, मिडफील्डर या फॉरवर्ड।';

  @override
  String get addSlot => 'स्लॉट जोड़ें';

  @override
  String get addVenueLevelGalleryImagesForYourBusinessProfile =>
      'अपनी बिज़नेस प्रोफ़ाइल के लिए वेन्यू की गैलरी इमेज जोड़ें।';

  @override
  String get addYourFirstCourtAndStartAcceptingBookings =>
      'अपना पहला कोर्ट जोड़ें और बुकिंग लेना शुरू करें।';

  @override
  String get addYourFirstCourtToContinueSetup =>
      'सेटअप जारी रखने के लिए अपना पहला कोर्ट जोड़ें।';

  @override
  String get addressAndMapCoordinates => 'पता और मैप कोऑर्डिनेट्स';

  @override
  String get addressExactLocationLongitudeAndLatitude =>
      'पता, सटीक लोकेशन, देशांतर और अक्षांश।';

  @override
  String get advance => 'एडवांस';

  @override
  String get advancePayment => 'एडवांस भुगतान';

  @override
  String get advancePaymentRequired => 'एडवांस भुगतान ज़रूरी';

  @override
  String get advancePaymentRequirementsAndQr =>
      'एडवांस भुगतान की शर्तें और QR।';

  @override
  String get advancePaymentType => 'एडवांस भुगतान का प्रकार';

  @override
  String get advanceToPay => 'चुकाने के लिए एडवांस';

  @override
  String get afternoon => 'दोपहर';

  @override
  String get all => 'सभी';

  @override
  String get allDay => 'पूरा दिन';

  @override
  String get allSlots => 'सभी स्लॉट';

  @override
  String get allVenues => 'सभी वेन्यू';

  @override
  String get allowCancellations => 'कैंसलेशन की अनुमति दें';

  @override
  String get alwaysImproving => 'हमेशा बेहतर होते हुए';

  @override
  String get am => 'AM';

  @override
  String get amenities => 'सुविधाएं';

  @override
  String get amenitiesAndFacilities => 'सुविधाएं और व्यवस्थाएं';

  @override
  String get amenitiesAndFeatures => 'सुविधाएं और फीचर्स';

  @override
  String get analytics => 'एनालिटिक्स';

  @override
  String get appDisplayLanguage => 'ऐप की भाषा';

  @override
  String get appTheme => 'ऐप थीम';

  @override
  String get calendar => 'कैलेंडर';

  @override
  String get chooseCalendar => 'कैलेंडर चुनें';

  @override
  String get englishCalendar => 'अंग्रेज़ी कैलेंडर';

  @override
  String get nepaliCalendar => 'नेपाली कैलेंडर';

  @override
  String get nepaliDateScript => 'नेपाली तारीख की लिपि';

  @override
  String get nepaliDateScriptSubtitle =>
      'नेपाली कैलेंडर की तारीखें कैसे लिखी जाएं';

  @override
  String get apply => 'लागू करें';

  @override
  String get applyFilter => 'फ़िल्टर लागू करें';

  @override
  String get applyFilters => 'फ़िल्टर लागू करें';

  @override
  String get approved => 'स्वीकृत';

  @override
  String get archive => 'आर्काइव';

  @override
  String get areaLandmarkOrStreetName => 'इलाका, लैंडमार्क या सड़क का नाम';

  @override
  String get ascending => 'आरोही क्रम';

  @override
  String get attachFiles => 'फ़ाइलें अटैच करें';

  @override
  String get autoFilled => 'अपने-आप भरा गया';

  @override
  String get autoGenerateFromFutsalName => 'फुटसल के नाम से अपने-आप बनाएं';

  @override
  String get availabilityCheckFailed => 'उपलब्धता जांच विफल रही';

  @override
  String get available => 'उपलब्ध';

  @override
  String get availableCourts => 'उपलब्ध कोर्ट';

  @override
  String get availableOffers => 'उपलब्ध ऑफ़र';

  @override
  String get avgDay => 'औसत / दिन';

  @override
  String get back => 'वापस';

  @override
  String get backgroundColor => 'बैकग्राउंड रंग';

  @override
  String get balanceDueLater => 'बाकी राशि बाद में देय';

  @override
  String get balanceDue => 'बकाया राशि';

  @override
  String get paidAmount => 'भुगतान की गई राशि';

  @override
  String get settlement => 'सेटलमेंट';

  @override
  String get requestedOn => 'अनुरोध की तारीख';

  @override
  String get paidOn => 'भुगतान की तारीख';

  @override
  String get updatedOn => 'अपडेट की तारीख';

  @override
  String get maximumPayable => 'अधिकतम देय';

  @override
  String get viewPaymentProof => 'भुगतान प्रमाण देखें';

  @override
  String get balancedPackageForActiveFutsalOperations =>
      'सक्रिय फुटसल संचालन के लिए संतुलित पैकेज।';

  @override
  String get basePrice => 'बेस कीमत';

  @override
  String get basic => 'बेसिक';

  @override
  String get basicInfo => 'बुनियादी जानकारी';

  @override
  String get basicInformation => 'बुनियादी जानकारी';

  @override
  String get basicPrice => 'बेसिक कीमत';

  @override
  String get bestForASingleVenueGettingOnline =>
      'ऑनलाइन आ रहे एक वेन्यू के लिए सबसे अच्छा।';

  @override
  String get biometricLogin => 'बायोमेट्रिक लॉगिन';

  @override
  String get block => 'ब्लॉक करें';

  @override
  String get bold => 'बोल्ड';

  @override
  String get bookCourtsManageMatchesAndKeepYourFutsalPlansMov11f51a89 =>
      'कोर्ट बुक करें, मैच मैनेज करें और बिना झंझट अपने फुटसल प्लान आगे बढ़ाएं।';

  @override
  String get bookNow => 'अभी बुक करें';

  @override
  String get bookingCompleted => 'आपकी बुकिंग पूरी हो गई';

  @override
  String get bookingCompletedMessage =>
      'आपके मैच के लिए कोर्ट होल्ड कर लिया गया है। खर्च का बंटवारा तय करने के लिए आगे बढ़ें।';

  @override
  String get booked => 'बुक हो चुका';

  @override
  String get bookedVia => 'इसके ज़रिए बुक किया';

  @override
  String get booking => 'बुकिंग';

  @override
  String get manualBooking => 'मैनुअल बुकिंग';

  @override
  String get bookingTypeManual => 'वॉक-इन';

  @override
  String get bookingTypeRegular => 'सामान्य';

  @override
  String get bookingTypeOnline => 'ऑनलाइन';

  @override
  String get bookingAlerts => 'बुकिंग अलर्ट';

  @override
  String get bookingAndCancellationTerms => 'बुकिंग और कैंसलेशन की शर्तें';

  @override
  String get bookingAndPayment => 'बुकिंग और भुगतान';

  @override
  String get bookingAndPaymentTitle => 'बुकिंग और भुगतान';

  @override
  String get bookingDetails => 'बुकिंग विवरण';

  @override
  String get bookingFee => 'बुकिंग शुल्क';

  @override
  String get bookingId => 'बुकिंग ID';

  @override
  String get bookingOverview => 'बुकिंग ओवरव्यू';

  @override
  String get bookingPolicies => 'बुकिंग नीतियां';

  @override
  String get bookingRequestSent => 'बुकिंग अनुरोध भेजा गया';

  @override
  String get bookings => 'बुकिंग';

  @override
  String get bookingsRemainOpenAndHolidayPricingCanApply =>
      'बुकिंग खुली रहती है और छुट्टी वाली कीमत लागू हो सकती है।';

  @override
  String get branding => 'ब्रांडिंग';

  @override
  String get brandingAndReview => 'ब्रांडिंग और समीक्षा';

  @override
  String get bulletList => 'बुलेट सूची';

  @override
  String get business => 'बिज़नेस';

  @override
  String get businessAndRegistration => 'बिज़नेस और रजिस्ट्रेशन';

  @override
  String get businessAssets => 'बिज़नेस एसेट्स';

  @override
  String get calculatingPrice => 'कीमत की गणना हो रही है…';

  @override
  String get call => 'कॉल करें';

  @override
  String get camera => 'कैमरा';

  @override
  String get canWeRescheduleTonightSBooking =>
      'क्या हम आज रात की बुकिंग का समय बदल सकते हैं?';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get okay => 'ठीक है';

  @override
  String get cancelBooking => 'बुकिंग रद्द करें';

  @override
  String get cancelBookingConfirmation =>
      'क्या आप वाकई यह बुकिंग रद्द करना चाहते हैं? इसे वापस नहीं लिया जा सकता।';

  @override
  String get keepBooking => 'बुकिंग रखें';

  @override
  String get bookingCancelledSuccessfully => 'आपकी बुकिंग रद्द कर दी गई है।';

  @override
  String get couldNotCancelBooking =>
      'बुकिंग रद्द नहीं हो सकी। कृपया फिर से कोशिश करें।';

  @override
  String get cancelled => 'रद्द';

  @override
  String get decline => 'अस्वीकार करें';

  @override
  String get groupInvitation => 'ग्रुप निमंत्रण';

  @override
  String get groupInvitationPrompt =>
      'आपको इस ग्रुप में शामिल होने के लिए आमंत्रित किया गया है।';

  @override
  String get categories => 'श्रेणियां';

  @override
  String get cats => 'श्रेणियां';

  @override
  String get change => 'बदलें';

  @override
  String get changeImage => 'इमेज बदलें';

  @override
  String get changePassword => 'पासवर्ड बदलें';

  @override
  String get changePhoto => 'फ़ोटो बदलें';

  @override
  String get charge => 'शुल्क';

  @override
  String get chargePerUnitPerHour => 'प्रति यूनिट प्रति घंटा शुल्क';

  @override
  String get chat => 'चैट';

  @override
  String get chatWithCustomer => 'ग्राहक से चैट करें';

  @override
  String get chatWithHost => 'होस्ट से चैट करें';

  @override
  String get messageHost => 'होस्ट को मैसेज करें';

  @override
  String get chatWithVenue => 'वेन्यू से चैट करें';

  @override
  String get cannotChatWithYourself => 'आप खुद से बातचीत शुरू नहीं कर सकते।';

  @override
  String get checkYourConnectionAndTryAgain =>
      'अपना कनेक्शन जांचें और फिर से कोशिश करें।';

  @override
  String get checkYourInboxAndSpamFolder =>
      'अपना इनबॉक्स और स्पैम फ़ोल्डर देखें।';

  @override
  String get chooseASavedImageOrUploadANewOne =>
      'सेव की गई इमेज चुनें या नई अपलोड करें।';

  @override
  String get chooseFile => 'फ़ाइल चुनें';

  @override
  String get choosePackage => 'पैकेज चुनें';

  @override
  String get chooseThePackageThatMatchesYourCurrentStageAndOp2398b90f =>
      'अपने मौजूदा चरण और संचालन की ज़रूरतों के हिसाब से पैकेज चुनें।';

  @override
  String get chooseVenue => 'वेन्यू चुनें';

  @override
  String get clear => 'साफ़ करें';

  @override
  String get clearAll => 'सब साफ़ करें';

  @override
  String get clearFormat => 'फ़ॉर्मेट हटाएं';

  @override
  String get clearInfoWhenYouNeedIt => 'ज़रूरत के समय साफ़ जानकारी।';

  @override
  String get clearSearch => 'खोज साफ़ करें';

  @override
  String get close => 'बंद करें';

  @override
  String get closeAFullDayOrOnlyASpecificHourRange =>
      'पूरा दिन या सिर्फ़ कुछ तय घंटे बंद करें।';

  @override
  String get closedAcceptWindowExpired => 'बंद। समय खत्म हो गया।';

  @override
  String get closedDate => 'बंद तारीख';

  @override
  String get closedDates => 'बंद तारीखें';

  @override
  String get code => 'कोड';

  @override
  String get collectNow => 'अभी वसूल करें';

  @override
  String get collectPaymentOrDepositBeforeABookingIsConfirmed =>
      'बुकिंग कन्फर्म होने से पहले भुगतान या डिपॉज़िट लें।';

  @override
  String get companyDocs => 'कंपनी दस्तावेज़';

  @override
  String get companyDocuments => 'कंपनी के दस्तावेज़';

  @override
  String get completeCourtDetails => 'कोर्ट का विवरण पूरा करें';

  @override
  String get completeTheRequiredDetails => 'ज़रूरी विवरण पूरा करें';

  @override
  String get completed => 'पूरा हुआ';

  @override
  String get configureDateAndTimeSlots => 'तारीख और टाइम स्लॉट सेट करें।';

  @override
  String get confirm => 'कन्फर्म करें';

  @override
  String get confirmBooking => 'बुकिंग कन्फर्म करें';

  @override
  String get confirmed => 'कन्फर्म्ड';

  @override
  String get connectThisGroupToAVenue => 'इस ग्रुप को किसी वेन्यू से जोड़ें';

  @override
  String get connected => 'जुड़ा हुआ';

  @override
  String get continueWithApple => 'Apple के साथ जारी रखें';

  @override
  String get continueWithGoogle => 'Google के साथ जारी रखें';

  @override
  String get conversationSettings => 'बातचीत सेटिंग्स';

  @override
  String get coordinates => 'कोऑर्डिनेट्स';

  @override
  String get notProvided => 'नहीं दिया गया';

  @override
  String get viewProfile => 'प्रोफ़ाइल देखें';

  @override
  String get couldNotApplyTheCouponPleaseTryAgain =>
      'कूपन लागू नहीं हो सका। कृपया फिर से कोशिश करें।';

  @override
  String get couldNotCheckAvailabilityPleaseTryAgain =>
      'उपलब्धता जांची नहीं जा सकी। कृपया फिर से कोशिश करें।';

  @override
  String get couldNotGetAppleCredentialsPleaseTryAgain =>
      'Apple क्रेडेंशियल नहीं मिल सके। कृपया फिर से कोशिश करें।';

  @override
  String get couldNotGetGoogleCredentialsPleaseTryAgain =>
      'Google क्रेडेंशियल नहीं मिल सके। कृपया फिर से कोशिश करें।';

  @override
  String get couldNotHoldThisSlotPleaseTryAgain =>
      'यह स्लॉट होल्ड नहीं हो सका। कृपया फिर से कोशिश करें।';

  @override
  String get couldNotIdentifyThisCourt => 'इस कोर्ट की पहचान नहीं हो सकी।';

  @override
  String get couldNotLoadBookings => 'बुकिंग लोड नहीं हो सकीं।';

  @override
  String get exportBookings => 'बुकिंग एक्सपोर्ट करें';

  @override
  String get exportingBookings => 'आपका एक्सपोर्ट तैयार हो रहा है…';

  @override
  String get couldNotExportBookings =>
      'बुकिंग एक्सपोर्ट नहीं हो सकीं। कृपया फिर से कोशिश करें।';

  @override
  String get noBookingsToExport =>
      'इन फ़िल्टर के लिए एक्सपोर्ट करने को कोई बुकिंग नहीं है।';

  @override
  String get exportedBookings => 'एक्सपोर्ट की गई बुकिंग';

  @override
  String get exportDownloadedTitle => 'बुकिंग ओवरव्यू सफलतापूर्वक डाउनलोड हुआ';

  @override
  String get exportReadyToView =>
      'आपका एक्सपोर्ट डिवाइस में सेव हो गया है और देखने के लिए तैयार है।';

  @override
  String get viewExport => 'देखें';

  @override
  String get exportSavedInDownloads => 'Downloads में सेव किया गया';

  @override
  String get exportSavedInFiles => 'Files ऐप में सेव किया गया';

  @override
  String get couldNotOpenExport =>
      'इस फ़ाइल को खोलने के लिए कोई ऐप नहीं मिला। देखने के लिए Excel या Google Sheets इंस्टॉल करें।';

  @override
  String get shareFile => 'फ़ाइल शेयर करें';

  @override
  String get couldNotLoadCategories => 'श्रेणियाँ लोड नहीं हो सकीं।';

  @override
  String get couldNotLoadSavedAuthenticationDetails =>
      'सेव की गई ऑथेंटिकेशन जानकारी लोड नहीं हो सकी।';

  @override
  String get couldNotLoadVenues => 'वेन्यू लोड नहीं हो सके।';

  @override
  String get couldNotParseAmenitiesAndFacilitiesFromServer =>
      'सर्वर से सुविधाएँ और फ़ैसिलिटी पढ़ी नहीं जा सकीं।';

  @override
  String get couldNotParseAmenitiesFromServer =>
      'सर्वर से सुविधाएँ पढ़ी नहीं जा सकीं।';

  @override
  String get couldNotParseAvailableCourtsFromServer =>
      'सर्वर से उपलब्ध कोर्ट पढ़े नहीं जा सके।';

  @override
  String get couldNotParseBookingDetailsFromServer =>
      'सर्वर से बुकिंग विवरण पढ़ा नहीं जा सका।';

  @override
  String get couldNotParseBookingsFromServer =>
      'सर्वर से बुकिंग पढ़ी नहीं जा सकीं।';

  @override
  String get couldNotParseCategoryFiltersFromServer =>
      'सर्वर से श्रेणी फ़िल्टर पढ़े नहीं जा सके।';

  @override
  String get couldNotParseCouponsFromServer =>
      'सर्वर से कूपन पढ़े नहीं जा सके।';

  @override
  String get couldNotParseMobileBannersFromServer =>
      'सर्वर से बैनर पढ़े नहीं जा सके।';

  @override
  String get couldNotParseNotificationsFromServer =>
      'सर्वर से नोटिफ़िकेशन पढ़े नहीं जा सके।';

  @override
  String get couldNotLoadNotifications => 'नोटिफ़िकेशन लोड नहीं हो सके।';

  @override
  String get couldNotParseCourtDetailsFromServer =>
      'सर्वर से कोर्ट विवरण पढ़ा नहीं जा सका।';

  @override
  String get couldNotParseCourtTypesFromServer =>
      'सर्वर से कोर्ट के प्रकार पढ़े नहीं जा सके।';

  @override
  String get couldNotParseCreatedMediaItemsFromServer =>
      'सर्वर से बनाए गए मीडिया आइटम पढ़े नहीं जा सके।';

  @override
  String get couldNotParseExpenseCategoriesFromServer =>
      'सर्वर से खर्च श्रेणियाँ पढ़ी नहीं जा सकीं।';

  @override
  String get couldNotParseExpensesFromServer =>
      'सर्वर से खर्च पढ़े नहीं जा सके।';

  @override
  String get couldNotParseFacilitiesFromServer =>
      'सर्वर से फ़ैसिलिटी पढ़ी नहीं जा सकीं।';

  @override
  String get couldNotParseFaqsFromServer => 'सर्वर से FAQs पढ़े नहीं जा सके।';

  @override
  String get couldNotParseFutsalBookingsFromServer =>
      'सर्वर से फुटसल बुकिंग पढ़ी नहीं जा सकीं।';

  @override
  String get couldNotParseHelpTopicsFromServer =>
      'सर्वर से सहायता विषय पढ़े नहीं जा सके।';

  @override
  String get couldNotParseHostDetailsFromServer =>
      'सर्वर से होस्ट का विवरण पढ़ा नहीं जा सका।';

  @override
  String get couldNotParseMatchFormatsFromServer =>
      'सर्वर से मैच फ़ॉर्मैट पढ़े नहीं जा सके।';

  @override
  String get couldNotParseMediaListFromServer =>
      'सर्वर से मीडिया सूची पढ़ी नहीं जा सकी।';

  @override
  String get couldNotParseReviewsFromServer =>
      'सर्वर से रिव्यू पढ़े नहीं जा सके।';

  @override
  String get couldNotParsePaymentQrFromServer =>
      'सर्वर से पेमेंट QR पढ़ा नहीं जा सका।';

  @override
  String get couldNotParsePublicServicesFromServer =>
      'सर्वर से सार्वजनिक सेवाएँ पढ़ी नहीं जा सकीं।';

  @override
  String get couldNotParsePublicTemplatesFromServer =>
      'सर्वर से सार्वजनिक टेम्पलेट पढ़े नहीं जा सके।';

  @override
  String get couldNotParseVenueCourtsFromServer =>
      'सर्वर से वेन्यू के कोर्ट पढ़े नहीं जा सके।';

  @override
  String get couldNotParseVenueDescriptionFromServer =>
      'सर्वर से वेन्यू का विवरण पढ़ा नहीं जा सका।';

  @override
  String get couldNotParseVenueSlotsFromServer =>
      'सर्वर से वेन्यू के स्लॉट पढ़े नहीं जा सके।';

  @override
  String get couldNotParseVenuesAndCourtsFromServer =>
      'सर्वर से वेन्यू और कोर्ट पढ़े नहीं जा सके।';

  @override
  String get couldNotParseVenuesFromServer =>
      'सर्वर से वेन्यू पढ़े नहीं जा सके।';

  @override
  String get couldNotParseYourWishlistFromServer =>
      'सर्वर से आपकी विशलिस्ट पढ़ी नहीं जा सकी।';

  @override
  String get couldNotSaveTheExpense => 'खर्च सेव नहीं हो सका।';

  @override
  String get couldNotSendOtpPleaseTryAgain =>
      'OTP नहीं भेजा जा सका। कृपया फिर से कोशिश करें।';

  @override
  String get otpSentSuccessfully =>
      'OTP सफलतापूर्वक भेजा गया। अपना ईमेल देखें।';

  @override
  String get createNewPassword => 'नया पासवर्ड बनाएँ';

  @override
  String get codeVerifiedChooseANewPassword =>
      'कोड सत्यापित हो गया। नया पासवर्ड चुनें।';

  @override
  String get court => 'कोर्ट';

  @override
  String get couldNotParsePrefix => 'पढ़ा नहीं जा सका: ';

  @override
  String get courtActions => 'कोर्ट एक्शन';

  @override
  String get courtIdentityDescriptionPhotosAndMemories =>
      'कोर्ट की पहचान, विवरण, फ़ोटो और यादें।';

  @override
  String get courtIdentityPricingTypeAndPlayingFormat =>
      'कोर्ट की पहचान, कीमत, प्रकार और खेल फ़ॉर्मैट';

  @override
  String get courtInfo => 'कोर्ट जानकारी';

  @override
  String get courtInformation => 'कोर्ट की जानकारी';

  @override
  String get courtName => 'कोर्ट का नाम';

  @override
  String get courtNotFound => 'कोर्ट नहीं मिला।';

  @override
  String get courtPhotos => 'कोर्ट की फ़ोटो';

  @override
  String get courtPhotosAndMemories => 'कोर्ट की फ़ोटो और यादें।';

  @override
  String get courtPhotosAndMemoriesLabel => 'कोर्ट की फ़ोटो और यादें';

  @override
  String get courtRules => 'कोर्ट के नियम';

  @override
  String get courtSetup => 'कोर्ट सेटअप';

  @override
  String get courtSpecificAmenitiesAndFacilities =>
      'कोर्ट-विशेष सुविधाएँ और फ़ैसिलिटी।';

  @override
  String get courtSpecificAmenitiesForThisCourt =>
      'इस कोर्ट के लिए विशेष सुविधाएँ।';

  @override
  String get courtType => 'कोर्ट का प्रकार';

  @override
  String get courtTypeSentenceCase => 'कोर्ट का प्रकार';

  @override
  String get courts => 'कोर्ट';

  @override
  String get coverImage => 'कवर इमेज';

  @override
  String get coverImageSentenceCase => 'कवर इमेज';

  @override
  String get coverMediaGalleryAndBusinessDocuments =>
      'कवर मीडिया, गैलरी और बिज़नेस दस्तावेज़।';

  @override
  String get createGroup => 'ग्रुप बनाएँ';

  @override
  String get createReusableBookingSlotsWithDaysAndTimes =>
      'दिन और समय के साथ दोबारा इस्तेमाल होने वाले बुकिंग स्लॉट बनाएँ';

  @override
  String get createShopPayload => 'शॉप पेलोड बनाएँ';

  @override
  String get createNewTeam => 'नई टीम बनाएँ';

  @override
  String get createTeam => 'टीम बनाएँ';

  @override
  String get customDatePrice => 'कस्टम तारीख की कीमत';

  @override
  String get customDatePrices => 'कस्टम तारीख की कीमतें';

  @override
  String get customRange => 'कस्टम अवधि';

  @override
  String get date => 'तारीख';

  @override
  String get dateOfBirth => 'जन्म तिथि';

  @override
  String get dateOrder => 'तारीख का क्रम';

  @override
  String get defineBookingRulesPaymentsAndVenueHousePolicies =>
      'बुकिंग नियम, पेमेंट और वेन्यू की हाउस पॉलिसी तय करें।';

  @override
  String get delete => 'डिलीट करें';

  @override
  String get deleteAccount => 'अकाउंट डिलीट करें';

  @override
  String get deleteAccountPrompt => 'अपना अकाउंट डिलीट करें?';

  @override
  String get deleteAccountWarning =>
      'इसे वापस नहीं किया जा सकता। नीचे दी गई हर चीज़ हमेशा के लिए हटा दी जाएगी।';

  @override
  String get deleteAccountLosesProfile =>
      'आपकी प्रोफ़ाइल, लॉगिन और बायोमेट्रिक एक्सेस';

  @override
  String get deleteAccountLosesBookings => 'आपकी बुकिंग और पेमेंट हिस्ट्री';

  @override
  String get deleteAccountLosesTeams => 'आपकी टीमें और विरोधी टीम के अनुरोध';

  @override
  String get deleteAccountConfirmationWord => 'DELETE';

  @override
  String get deleteAccountSubtitle => 'अपना अकाउंट और डेटा हमेशा के लिए हटाएँ';

  @override
  String get deleteAccountReason => 'डिलीट करने का कारण';

  @override
  String get deleteAccountReasonHint =>
      'हमें बताएँ कि आप अपना अकाउंट क्यों डिलीट कर रहे हैं';

  @override
  String get deleteAccountReasonRequired =>
      'अकाउंट डिलीट करने से पहले कृपया कारण लिखें।';

  @override
  String get accountDeleted => 'आपका अकाउंट डिलीट हो गया है';

  @override
  String get deletingAccount => 'अकाउंट डिलीट हो रहा है…';

  @override
  String get deleteCourt => 'कोर्ट डिलीट करें';

  @override
  String get deleteCourtPrompt => 'कोर्ट डिलीट करें?';

  @override
  String get deleteFile => 'फ़ाइल डिलीट करें?';

  @override
  String get deleteFutsal => 'फुटसल डिलीट करें';

  @override
  String get deleteMessage => 'मैसेज डिलीट करें?';

  @override
  String get deleteMessageAction => 'मैसेज डिलीट करें';

  @override
  String get deleteSlot => 'स्लॉट डिलीट करें';

  @override
  String get deleteTeam => 'टीम डिलीट करें?';

  @override
  String get deposit => 'डिपॉज़िट';

  @override
  String get depositRefundable => 'डिपॉज़िट (रिफ़ंडेबल)';

  @override
  String get descending => 'घटते क्रम में';

  @override
  String get describeYourCancellationAndRefundPolicy =>
      'अपनी कैंसलेशन और रिफ़ंड पॉलिसी लिखें...';

  @override
  String get describeYourFutsalFacilitiesAndWhatMakesItSpecial =>
      'अपने फुटसल, सुविधाओं और उसे खास बनाने वाली बातों के बारे में लिखें।';

  @override
  String get description => 'विवरण';

  @override
  String get descriptionAboutYourCourt => 'अपने कोर्ट के बारे में विवरण...';

  @override
  String get descriptionAboutYourFutsal => 'अपने वेन्यू के बारे में विवरण...';

  @override
  String get designedAroundTheWayLocalPlayersActuallyBook =>
      'स्थानीय खिलाड़ी जैसे असल में बुक करते हैं, उसी हिसाब से बनाया गया।';

  @override
  String get digitalProductsForModernSportsBusinesses =>
      'आधुनिक स्पोर्ट्स बिज़नेस के लिए डिजिटल प्रोडक्ट।';

  @override
  String get directions => 'दिशा-निर्देश';

  @override
  String get discount => 'छूट';

  @override
  String get discountType => 'छूट का प्रकार';

  @override
  String get discounts => 'छूट';

  @override
  String get document => 'दस्तावेज़';

  @override
  String get documentMustBeSmallerThan10Mb =>
      'दस्तावेज़ 10 MB से छोटा होना चाहिए।';

  @override
  String get done => 'हो गया';

  @override
  String get dragToReorderFirstImageIsTheCover =>
      'क्रम बदलने के लिए खींचें। पहली इमेज कवर होगी।';

  @override
  String get eGCourtAMainField => 'जैसे: Court A, Main Field';

  @override
  String get eGFootballSize5 => 'जैसे: फ़ुटबॉल · साइज़ 5';

  @override
  String get eGMorningSlot => 'जैसे: सुबह का स्लॉट';

  @override
  String get eGTurfRepairMonthlyRent => 'जैसे: टर्फ रिपेयर, मासिक किराया';

  @override
  String get eGWeekendFutsalTeam => 'जैसे: Weekend Futsal Team';

  @override
  String get edit => 'एडिट करें';

  @override
  String get edited => 'एडिट किया गया · ';

  @override
  String get elite => 'एलीट';

  @override
  String get emailAddress => 'ईमेल पता';

  @override
  String get enableUsersToCancelConfirmedBookingsBeforeMatchDay =>
      'यूज़र्स को मैच के दिन से पहले कन्फ़र्म बुकिंग कैंसल करने दें।';

  @override
  String get endTime => 'समाप्ति समय';

  @override
  String get enterCouponCode => 'कूपन कोड डालें';

  @override
  String get enterCurrentPassword => 'मौजूदा पासवर्ड डालें';

  @override
  String get enterFutsalClubName => 'वेन्यू का नाम डालें';

  @override
  String get enterFutsalRegistrationNumber => 'वेन्यू रजिस्ट्रेशन नंबर डालें';

  @override
  String get enterNewPassword => 'नया पासवर्ड डालें';

  @override
  String get enterVenueId => 'वेन्यू ID डालें';

  @override
  String get enterYourAddress => 'अपना पता डालें';

  @override
  String get enterYourCurrentPasswordAndChooseANewOne =>
      'अपना मौजूदा पासवर्ड डालें और नया पासवर्ड चुनें।';

  @override
  String get enterYourEmailAndWeWillSendYouAnOtpCode =>
      'अपना ईमेल डालें, हम आपको OTP कोड भेजेंगे।';

  @override
  String get enterYourFullName => 'अपना पूरा नाम डालें';

  @override
  String get enterYourPassword => 'अपना पासवर्ड डालें';

  @override
  String get entries => 'एंट्री';

  @override
  String get establishedYear => 'स्थापना वर्ष';

  @override
  String get evening => 'शाम';

  @override
  String get exactLocation => 'सटीक लोकेशन';

  @override
  String get exactLocationSentenceCase => 'सटीक लोकेशन';

  @override
  String get exampleNonMarkingShoesOnlyReport15MinutesEarlyNo3d1a39a7 =>
      'उदाहरण: केवल नॉन-मार्किंग जूते, 15 मिनट पहले पहुँचें, बाहर का खाना मना है।';

  @override
  String get expenseDate => 'खर्च की तारीख';

  @override
  String get expenseNotFound => 'खर्च नहीं मिला।';

  @override
  String get expenses => 'खर्च';

  @override
  String get facilities => 'सुविधाएँ';

  @override
  String get faqs => 'FAQs';

  @override
  String get fastBooking => 'तेज़ बुकिंग';

  @override
  String get features => 'फ़ीचर';

  @override
  String get fetchingYourSavedMediaFromTheServer =>
      'सर्वर से आपकी सेव की गई मीडिया ला रहे हैं।';

  @override
  String get file => 'फ़ाइल';

  @override
  String get filterByDate => 'तारीख से फ़िल्टर करें';

  @override
  String get filterLibrary => 'लाइब्रेरी फ़िल्टर करें';

  @override
  String get filtersAndSorting => 'फ़िल्टर और सॉर्टिंग';

  @override
  String get flat => 'फ़्लैट';

  @override
  String get forPremiumVenuesAndMultiCourtOperators =>
      'प्रीमियम वेन्यू और मल्टी-कोर्ट ऑपरेटर्स के लिए।';

  @override
  String get forgotPassword => 'पासवर्ड भूल गए';

  @override
  String get forgotPasswordPrompt => 'पासवर्ड भूल गए?';

  @override
  String get fromDate => 'शुरुआती तारीख';

  @override
  String get fromServerSuffix => ' (सर्वर से)।';

  @override
  String get fullDay => 'पूरा दिन';

  @override
  String get futsal => 'वेन्यू';

  @override
  String get futsalAddress => 'वेन्यू का पता';

  @override
  String get futsalBookingSimplified => 'फुटसल बुकिंग, अब आसान।';

  @override
  String get futsalBookings => 'फुटसल बुकिंग';

  @override
  String get futsalClubName => 'वेन्यू का नाम';

  @override
  String get addBooking => 'बुकिंग जोड़ें';

  @override
  String get venueBookings => 'वेन्यू बुकिंग';

  @override
  String get playerCourtOrBookingId => 'खिलाड़ी, कोर्ट या बुकिंग ID';

  @override
  String get venueCourtOrBookingId => 'वेन्यू, कोर्ट या बुकिंग ID';

  @override
  String get allSports => 'सभी खेल';

  @override
  String get needsYourConfirmation => 'आपकी पुष्टि बाकी';

  @override
  String get verifyPaymentBeforeConfirming =>
      'पहले भुगतान जाँचकर स्वीकृत करें, फिर बुकिंग स्वीकार करें।';

  @override
  String bookingsShown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बुकिंग',
    );
    return '$_temp0';
  }

  @override
  String get allVenueTypes => 'सभी प्रकार';

  @override
  String get noBookingsForVenueType =>
      'इस वेन्यू प्रकार के लिए कोई बुकिंग नहीं।';

  @override
  String get venueType => 'वेन्यू का प्रकार';

  @override
  String get selectVenueType => 'वेन्यू का प्रकार चुनें';

  @override
  String get loadingVenueTypes => 'वेन्यू के प्रकार लोड हो रहे हैं...';

  @override
  String get couldNotLoadVenueTypes => 'वेन्यू के प्रकार लोड नहीं हो सके।';

  @override
  String get venueTypeLockedAfterApproval =>
      'वेन्यू स्वीकृत होने के बाद उसका प्रकार बदला नहीं जा सकता।';

  @override
  String get chooseVenueTypeYouPrefer => 'अपनी पसंद का वेन्यू प्रकार चुनें';

  @override
  String get noVenueTypesAvailable => 'कोई वेन्यू प्रकार उपलब्ध नहीं है।';

  @override
  String get futsalGmailCom => 'futsal@gmail.com';

  @override
  String get futsalInformation => 'वेन्यू की जानकारी';

  @override
  String get futsalName => 'फुटसल का नाम';

  @override
  String get futsalPortfolio => 'वेन्यू पोर्टफ़ोलियो';

  @override
  String get futsalRules => 'फुटसल के नियम';

  @override
  String get futsalSteps => 'वेन्यू स्टेप्स';

  @override
  String get gallery => 'गैलरी';

  @override
  String get general => 'सामान्य';

  @override
  String get goBack => 'वापस जाएँ';

  @override
  String get appleSignInFailedPleaseTryAgain =>
      'Apple साइन-इन विफल रहा। कृपया फिर से कोशिश करें।';

  @override
  String get appleSignInIsNotAvailableOnThisDevice =>
      'इस डिवाइस पर Apple साइन-इन उपलब्ध नहीं है।';

  @override
  String get googleSignInFailedPleaseTryAgain =>
      'Google साइन-इन विफल रहा। कृपया फिर से कोशिश करें।';

  @override
  String get googleSignInIsNotConfiguredMissingGoogleServerClientId =>
      'Google साइन-इन कॉन्फ़िगर नहीं है। GOOGLE_SERVER_CLIENT_ID मौजूद नहीं है।';

  @override
  String get group => 'ग्रुप';

  @override
  String get growth => 'ग्रोथ';

  @override
  String get hamroFutsal => 'Hamro Futsal';

  @override
  String get hamroFutsalIsBuiltToMakeLocalFutsalEasierForPl2dfd0648 =>
      'Hamro Futsal खिलाड़ियों, टीमों और वेन्यू मालिकों के लिए लोकल फुटसल को आसान बनाने के लिए बनाया गया है। उपलब्ध कोर्ट खोजें, सुविधाओं की तुलना करें और भरोसे के साथ बुक करें।';

  @override
  String get hamroFutsalArena => 'Hamro Futsal Arena';

  @override
  String get hamroFutsalArenaSlugExample => 'hamro-futsal-arena';

  @override
  String get hamroFutsalV100 => 'Hamro Futsal · v1.0.0';

  @override
  String get handOverEquipmentAndStartARentalTimer =>
      'सामान सौंपें और किराये का टाइमर शुरू करें।';

  @override
  String get helloHamrofutsalCom => 'hello@hamrofutsal.com';

  @override
  String get helloSirGoodMorning => 'नमस्ते सर, सुप्रभात।';

  @override
  String get help => 'मदद';

  @override
  String get helpAndFaq => 'मदद और FAQ';

  @override
  String get videos => 'वीडियो';

  @override
  String get helpAndSupport => 'मदद और सपोर्ट';

  @override
  String get helpfulSupport => 'मददगार सपोर्ट';

  @override
  String get feedback => 'फ़ीडबैक';

  @override
  String get feedbackTitle => 'अपना फ़ीडबैक दें';

  @override
  String get feedbackSubtitle =>
      'हमें बताएँ कि क्या अच्छा लगा और प्लेटफ़ॉर्म या सेवाओं में हम क्या सुधार कर सकते हैं।';

  @override
  String get feedbackType => 'फ़ीडबैक का प्रकार';

  @override
  String get feedbackCategory => 'श्रेणी';

  @override
  String get feedbackMessage => 'आपका फ़ीडबैक';

  @override
  String get feedbackContact => 'संपर्क नंबर या ईमेल (वैकल्पिक)';

  @override
  String get feedbackSuccess =>
      'फ़ीडबैक देने के लिए धन्यवाद। हमें यह सफलतापूर्वक मिल गया है।';

  @override
  String get feedbackPlatform => 'प्लेटफ़ॉर्म';

  @override
  String get feedbackServices => 'सेवाएँ';

  @override
  String get feedbackBoth => 'दोनों';

  @override
  String get feedbackBug => 'बग / समस्या';

  @override
  String get feedbackSuggestion => 'सुझाव';

  @override
  String get feedbackPraise => 'सराहना';

  @override
  String get submitFeedback => 'फ़ीडबैक भेजें';

  @override
  String get feedbackHelpNote =>
      'आपका फ़ीडबैक ऐप अनुभव, सपोर्ट प्रक्रिया और सेवा की गुणवत्ता सुधारने में मदद करता है।';

  @override
  String get highlightTheServicesAndOnSiteFacilitiesYourVenueOffers =>
      'अपने वेन्यू की सेवाएँ और ऑन-साइट सुविधाएँ दिखाएँ।';

  @override
  String get highlightWhatYourFutsalOffers =>
      'दिखाएँ कि आपका वेन्यू क्या ऑफ़र करता है';

  @override
  String get holidayDates => 'छुट्टी की तारीखें';

  @override
  String get holidayPrice => 'छुट्टी की कीमत';

  @override
  String get home => 'होम';

  @override
  String get hostedBy => 'होस्ट';

  @override
  String get hour => 'घंटा';

  @override
  String get hourLowercase => 'घंटा';

  @override
  String get perHourSuffix => '/ घंटा';

  @override
  String get hourly => 'प्रति घंटा';

  @override
  String get hoursPlayed => 'खेले गए घंटे';

  @override
  String get houseRulesForPlayersAndBookings =>
      'खिलाड़ियों और बुकिंग के लिए हाउस रूल्स।';

  @override
  String get howRefundsAndCancellationsAreHandled =>
      'रिफ़ंड और कैंसलेशन कैसे संभाले जाते हैं।';

  @override
  String get iAgreeToTheTermsAndPrivacyPolicy =>
      'मैं शर्तों और प्राइवेसी पॉलिसी से सहमत हूँ।';

  @override
  String get iConfirmTheBookingDetailsAreCorrectAndAcceptTheCabab03b =>
      'मैं पुष्टि करता/करती हूँ कि बुकिंग विवरण सही है और कैंसलेशन व रिफ़ंड पॉलिसी स्वीकार करता/करती हूँ।';

  @override
  String get iSawTheFutsalSlotYouPostedYesterday =>
      'मैंने आपका कल पोस्ट किया हुआ फुटसल स्लॉट देखा।';

  @override
  String get image => 'इमेज';

  @override
  String get importantNote => 'ज़रूरी नोट';

  @override
  String get inactive => 'निष्क्रिय';

  @override
  String get information => 'जानकारी';

  @override
  String get insert => 'डालें';

  @override
  String get insertLink => 'लिंक डालें';

  @override
  String get invalidAuthenticationResponseFromServer =>
      'सर्वर से अमान्य ऑथेंटिकेशन रिस्पॉन्स।';

  @override
  String get invalidCreateFutsalResponseFromServer =>
      'वेन्यू बनाने पर सर्वर से अमान्य रिस्पॉन्स।';

  @override
  String get invalidProfileResponseFromServer =>
      'सर्वर से अमान्य प्रोफ़ाइल रिस्पॉन्स।';

  @override
  String get italic => 'इटैलिक';

  @override
  String get jpgPngOrPdfUpTo10Mb => 'JPG, PNG या PDF · 10 MB तक';

  @override
  String get jpgOrPngUpTo10Mb => 'JPG या PNG · 10 MB तक';

  @override
  String get kathmandu => 'काठमांडू';

  @override
  String get keepYourAccountSecure => 'अपना अकाउंट सुरक्षित रखें';

  @override
  String get language => 'भाषा';

  @override
  String get latitude => 'अक्षांश';

  @override
  String get legalAndSupportingCompanyDocuments =>
      'कानूनी और सहायक कंपनी दस्तावेज़।';

  @override
  String get didntReceiveCode => 'कोड नहीं मिला';

  @override
  String get link => 'लिंक';

  @override
  String get linkCopiedToClipboard => 'लिंक क्लिपबोर्ड पर कॉपी हो गया।';

  @override
  String get listYourFutsalHouseRulesForPlayers =>
      'खिलाड़ियों के लिए अपने वेन्यू के हाउस रूल्स लिखें...';

  @override
  String get loadingAvailableCoupons => 'उपलब्ध कूपन लोड हो रहे हैं…';

  @override
  String get loadingCategories => 'श्रेणियाँ लोड हो रही हैं…';

  @override
  String get loadingMediaLibrary => 'मीडिया लाइब्रेरी लोड हो रही है...';

  @override
  String get location => 'लोकेशन';

  @override
  String get locationDetails => 'लोकेशन विवरण';

  @override
  String get locationUnavailable => 'लोकेशन उपलब्ध नहीं है';

  @override
  String get lockedWhileUnderReviewThisSelectionCannotBeChanged =>
      'रिव्यू के दौरान लॉक है — यह चयन बदला नहीं जा सकता।';

  @override
  String get logo => 'लोगो';

  @override
  String get logoutFailedPleaseTryAgain =>
      'लॉगआउट विफल रहा। कृपया फिर से कोशिश करें।';

  @override
  String get logoutSuccessful => 'लॉगआउट सफल रहा';

  @override
  String get passwordUpdatedPleaseLogIn =>
      'पासवर्ड अपडेट हो गया। कृपया फिर से लॉग इन करें।';

  @override
  String get longitude => 'देशांतर';

  @override
  String get lookingForAFriendlyCompetitiveFutsalMatch =>
      'एक दोस्ताना लेकिन प्रतिस्पर्धी फुटसल मैच की तलाश में।';

  @override
  String get loserCoversTheLargerShareSettleTheAmountAfterThe2a150fda =>
      'हारने वाली टीम बड़ा हिस्सा देती है। मैच के नतीजे के बाद रकम सेटल करें।';

  @override
  String get loserPays => 'हारने वाला भरेगा';

  @override
  String get madeForFutsal => 'फुटसल के लिए बनाया गया';

  @override
  String get manageBookingAndPaymentSettings =>
      'बुकिंग और पेमेंट सेटिंग्स मैनेज करें';

  @override
  String get manageCourt => 'कोर्ट मैनेज करें';

  @override
  String get manageCourtsInCompactView => 'कॉम्पैक्ट व्यू में कोर्ट मैनेज करें';

  @override
  String get manageFutsal => 'फुटसल मैनेज करें';

  @override
  String get margin => 'मार्जिन';

  @override
  String get markReturned => 'लौटाया गया मार्क करें';

  @override
  String get markWeekendDaysHolidayDatesAndClosedDates =>
      'वीकेंड, छुट्टी की तारीखें और बंद तारीखें मार्क करें।';

  @override
  String get matchDate => 'मैच की तारीख';

  @override
  String get matchFormat => 'मैच फ़ॉर्मैट';

  @override
  String get matchTime => 'मैच का समय';

  @override
  String get matchReady => 'मैच के लिए तैयार';

  @override
  String get matchType => 'मैच का प्रकार';

  @override
  String get matchesTheBackendSchemaYouShared =>
      'आपके शेयर किए गए बैकएंड स्कीमा से मेल खाता है।';

  @override
  String get maxPlayers => 'अधिकतम खिलाड़ी';

  @override
  String get members => 'सदस्य';

  @override
  String get memories => 'यादें';

  @override
  String get message => 'मैसेज';

  @override
  String get messages => 'मैसेज';

  @override
  String get minute => 'मिनट';

  @override
  String get morning => 'सुबह';

  @override
  String get myBookings => 'मेरी बुकिंग';

  @override
  String get myTeams => 'मेरी टीमें';

  @override
  String get nameBasePriceAndCourtType => 'नाम, बेस प्राइस और कोर्ट का प्रकार।';

  @override
  String get nameExampleCom => 'name@example.com';

  @override
  String get nameFutsalCom => 'name@futsal.com';

  @override
  String get nepal => 'नेपाल';

  @override
  String get netProfit => 'शुद्ध लाभ';

  @override
  String get netRevenue => 'शुद्ध आय';

  @override
  String get newCourt => 'नया कोर्ट';

  @override
  String get newExpense => 'नया खर्च';

  @override
  String get newFutsal => 'नया वेन्यू';

  @override
  String get newRental => 'नया किराया';

  @override
  String get newRequest => 'मैच पोस्ट करें';

  @override
  String get completeRequest => 'अपनी पोस्ट पूरी करें';

  @override
  String get completeSetup => 'पूरा करें';

  @override
  String get newTeam => 'नई टीम';

  @override
  String get showPlayers => 'खिलाड़ी दिखाएँ';

  @override
  String get hidePlayers => 'खिलाड़ी छिपाएँ';

  @override
  String get newToday => 'आज नए';

  @override
  String get noAmenitiesInThisCategory => 'इस श्रेणी में कोई सुविधा नहीं है।';

  @override
  String get noAmenitiesInformationAvailableYet =>
      'सुविधाओं की जानकारी अभी उपलब्ध नहीं है।';

  @override
  String get noBookingPolicyAddedYet => 'अभी तक कोई बुकिंग नीति नहीं जोड़ी गई।';

  @override
  String get noClosedDatesAdded => 'बंद रहने की कोई तारीख नहीं जोड़ी गई।';

  @override
  String get noCourtActivity => 'कोर्ट पर कोई गतिविधि नहीं।';

  @override
  String get noCourtTypesAvailable => 'कोई कोर्ट प्रकार उपलब्ध नहीं है।';

  @override
  String get noCourtsAddedYet => 'अभी तक कोई कोर्ट नहीं जोड़ा गया';

  @override
  String get noCourtsAvailable => 'कोई कोर्ट उपलब्ध नहीं';

  @override
  String get openingVenue => 'वेन्यू खुल रहा है…';

  @override
  String get couldNotOpenThisLink => 'यह लिंक नहीं खुल सका';

  @override
  String get venueNotAvailable => 'वेन्यू उपलब्ध नहीं';

  @override
  String get thisVenueIsNoLongerListed =>
      'यह वेन्यू अब सूची में नहीं है, या लिंक बदल गया है।';

  @override
  String get browseVenues => 'वेन्यू देखें';

  @override
  String get pageNotFound => 'पेज नहीं मिला';

  @override
  String get thatLinkDoesNotOpenAnythingInTheApp =>
      'वह लिंक ऐप में कुछ भी नहीं खोलता।';

  @override
  String get allCourtsBookedOrUnavailable =>
      'सभी कोर्ट बुक हैं या उपलब्ध नहीं हैं';

  @override
  String get selectedDatesCourtsAreAlreadyBookedOrUnavai0f4a71b2 =>
      'चुनी गई तारीख के कोर्ट पहले से बुक हैं या उपलब्ध नहीं हैं, कृपया कोई दूसरी तारीख चुनें।';

  @override
  String get noCourtsYet => 'अभी तक कोई कोर्ट नहीं';

  @override
  String get noCustomerActivity => 'ग्राहक की कोई गतिविधि नहीं।';

  @override
  String get noDescriptionAvailableForThisCourtYet =>
      'इस कोर्ट का विवरण अभी उपलब्ध नहीं है।';

  @override
  String get noEquipmentYet => 'अभी तक कोई उपकरण नहीं';

  @override
  String get noExpensesRecordedForThisRange =>
      'इस अवधि में कोई खर्च दर्ज नहीं है।';

  @override
  String get noFavouritesYet => 'अभी तक कोई पसंदीदा नहीं';

  @override
  String get noHolidayDatesAdded => 'छुट्टी की कोई तारीख नहीं जोड़ी गई।';

  @override
  String get noMatchingMembers => 'कोई मिलता-जुलता सदस्य नहीं';

  @override
  String get noMatchFormatsAvailable => 'कोई मैच फ़ॉर्मेट उपलब्ध नहीं है।';

  @override
  String get noMatchingVenues => 'कोई मिलता-जुलता वेन्यू नहीं';

  @override
  String get noMediaFound => 'कोई मीडिया नहीं मिला';

  @override
  String get noMembersAvailable => 'कोई सदस्य उपलब्ध नहीं';

  @override
  String get noMembersFound => 'कोई सदस्य नहीं मिला';

  @override
  String get noMessagesYet => 'अभी तक कोई संदेश नहीं';

  @override
  String get noRecentBookings => 'कोई हालिया बुकिंग नहीं';

  @override
  String get noRulesListedYet => 'अभी तक कोई नियम नहीं जोड़ा गया।';

  @override
  String get noSlotConfigurationAddedYetAddASlotToDefineTheBo243e88c0 =>
      'अभी तक कोई स्लॉट सेटअप नहीं जोड़ा गया। इस कोर्ट का बुकिंग शेड्यूल तय करने के लिए स्लॉट जोड़ें।';

  @override
  String get noSlotsFound => 'कोई स्लॉट नहीं मिला';

  @override
  String get noTeamsYet => 'अभी तक कोई टीम नहीं';

  @override
  String get noTimeSlotsAreAvailableForThisDate =>
      'इस तारीख के लिए कोई टाइम स्लॉट उपलब्ध नहीं है।';

  @override
  String get noTrendYet => 'अभी तक कोई ट्रेंड नहीं';

  @override
  String get noUploadsYet => 'अभी तक कोई अपलोड नहीं';

  @override
  String get noVenueActivity => 'वेन्यू पर कोई गतिविधि नहीं।';

  @override
  String get noVenuesFound => 'कोई वेन्यू नहीं मिला';

  @override
  String get note => 'नोट';

  @override
  String get notes => 'नोट्स';

  @override
  String get nothingToBreakDown => 'दिखाने के लिए कोई ब्योरा नहीं';

  @override
  String get notifications => 'सूचनाएँ';

  @override
  String get notifyMeWhenSomeoneWantsToPlay =>
      'जब कोई खेलना चाहे तो मुझे सूचित करें';

  @override
  String get npr => 'NPR';

  @override
  String get numberedList => 'क्रमांकित सूची';

  @override
  String get occasionalOffersAndUpdatesByEmail =>
      'ईमेल से कभी-कभार ऑफ़र और अपडेट';

  @override
  String get occupancy => 'ऑक्यूपेंसी';

  @override
  String get offerRefundsWhenCancellationsMeetYourVenuePolicy =>
      'जब रद्दीकरण आपकी वेन्यू नीति के अनुसार हो, तब रिफ़ंड दें।';

  @override
  String get ohYesPleaseSendYourBookingDetails =>
      'हाँ, कृपया अपनी बुकिंग की जानकारी भेजें।';

  @override
  String get onRent => 'किराये पर';

  @override
  String get documentUploadRequirements =>
      'केवल डिवाइस की फ़ाइलों से — इमेज (JPG, PNG, WebP), PDF या Word। अधिकतम 10 MB। यहाँ गैलरी का उपयोग नहीं होता।';

  @override
  String get openInMaps => 'मैप्स में खोलें';

  @override
  String get openstreetmap => '© OpenStreetMap';

  @override
  String get operationalPhotosForThisSpecificCourt =>
      'इस कोर्ट की संचालन संबंधी फ़ोटो।';

  @override
  String get opponentMatch => 'प्रतिद्वंद्वी मैच';

  @override
  String get opponentRequests => 'प्रतिद्वंद्वी अनुरोध';

  @override
  String get opponentTeam => 'प्रतिद्वंद्वी टीम';

  @override
  String get optionalPricesForOneOffDates =>
      'खास तारीखों के लिए वैकल्पिक कीमतें।';

  @override
  String get optionalVenue => 'वैकल्पिक वेन्यू';

  @override
  String get optionalVisualIdentityAndFinalConfirmation =>
      'वैकल्पिक विज़ुअल पहचान और अंतिम पुष्टि।';

  @override
  String get or => 'या';

  @override
  String get orProvideADirectImageUrl => 'या सीधा इमेज URL दें';

  @override
  String get organizeGamesWithLessEffort => 'कम मेहनत में गेम आयोजित करें।';

  @override
  String get otpVerification => 'OTP सत्यापन';

  @override
  String get otpVerificationFailedPleaseTryAgain =>
      'OTP सत्यापन विफल रहा। कृपया फिर से कोशिश करें।';

  @override
  String get overview => 'अवलोकन';

  @override
  String get overviewAndImportantDetails => 'अवलोकन और महत्वपूर्ण जानकारी';

  @override
  String get package => 'पैकेज';

  @override
  String get paidVia => 'भुगतान का माध्यम';

  @override
  String get panLicenseRegistrationEtc => 'PAN, लाइसेंस, रजिस्ट्रेशन, आदि।';

  @override
  String get participants => 'प्रतिभागी';

  @override
  String get payNowAdvance => 'अभी भुगतान करें (एडवांस)';

  @override
  String get payableNow => 'अभी देय';

  @override
  String get payment => 'भुगतान';

  @override
  String get paymentMethod => 'भुगतान का तरीका';

  @override
  String get paymentProof => 'भुगतान का प्रमाण';

  @override
  String get paymentQr => 'भुगतान QR';

  @override
  String get paymentStatus => 'भुगतान स्थिति';

  @override
  String get pending => 'लंबित';

  @override
  String get percentage => 'प्रतिशत';

  @override
  String get personalDetails => 'व्यक्तिगत जानकारी';

  @override
  String get phoneNumber => 'फ़ोन नंबर';

  @override
  String get photosAndMemories => 'फ़ोटो और यादें';

  @override
  String get pickDatesAndSlotsQuickly => 'तारीख और स्लॉट जल्दी चुनें।';

  @override
  String get pickExactLocation => 'सटीक लोकेशन चुनें';

  @override
  String get pickFrom => 'यहाँ से चुनें...';

  @override
  String get pickCorrectedFileToReplacePrefix =>
      'बदलने के लिए सही फ़ाइल चुनें: ';

  @override
  String get pickTheOperationalPackageThatFitsYourBusiness =>
      'अपने व्यवसाय के अनुरूप संचालन पैकेज चुनें।';

  @override
  String get playerFacingFacilitiesForThisCourt =>
      'इस कोर्ट पर खिलाड़ियों के लिए सुविधाएँ।';

  @override
  String get playerOptions => 'खिलाड़ी विकल्प';

  @override
  String get players => 'खिलाड़ी';

  @override
  String get pleaseConfirmTheDetailsBeforeBooking =>
      'बुक करने से पहले कृपया जानकारी की पुष्टि करें।';

  @override
  String get pleaseShareTheLocationPinOnceAgain =>
      'कृपया लोकेशन पिन एक बार फिर भेजें।';

  @override
  String get pm => 'PM';

  @override
  String get pngJpgJpegWebp => 'PNG, JPG, JPEG, WEBP';

  @override
  String get policies => 'नीतियाँ';

  @override
  String get policyAndRules => 'नीति और नियम';

  @override
  String get preferences => 'प्राथमिकताएँ';

  @override
  String get price => 'कीमत';

  @override
  String get priceBreakdown => 'कीमत का ब्योरा';

  @override
  String get priceRange => 'कीमत सीमा';

  @override
  String get pricingOperationalDetailsAndRegistrationInformation =>
      'कीमतें, संचालन संबंधी जानकारी और रजिस्ट्रेशन विवरण।';

  @override
  String get primaryBusinessThumbnailForTheFutsalListing =>
      'वेन्यू लिस्टिंग के लिए मुख्य बिज़नेस थंबनेल।';

  @override
  String get primaryFutsalCoverImage => 'वेन्यू की मुख्य कवर इमेज।';

  @override
  String get privacyFirst => 'प्राइवेसी पहले';

  @override
  String get profile => 'प्रोफ़ाइल';

  @override
  String get profilePhoto => 'प्रोफ़ाइल फ़ोटो';

  @override
  String get profileUpdatedSuccessfully => 'प्रोफ़ाइल सफलतापूर्वक अपडेट हो गई।';

  @override
  String get promotionalEmails => 'प्रमोशनल ईमेल';

  @override
  String get proof => 'प्रमाण';

  @override
  String get publicIdentityAndContactDetailsOfYourFutsal =>
      'आपके फुटसल की सार्वजनिक पहचान और संपर्क जानकारी।';

  @override
  String get purpose => 'उद्देश्य';

  @override
  String get pushNotifications => 'पुश सूचनाएँ';

  @override
  String get qrCodeUsedForAdvancePayment =>
      'एडवांस भुगतान के लिए इस्तेमाल होने वाला QR कोड।';

  @override
  String get qrUnavailable => 'QR उपलब्ध नहीं';

  @override
  String get quote => 'उद्धरण';

  @override
  String get rankings => 'रैंकिंग';

  @override
  String get rating => 'रेटिंग';

  @override
  String get reEnterNewPassword => 'नया पासवर्ड दोबारा डालें';

  @override
  String get reEnterYourPassword => 'अपना पासवर्ड दोबारा डालें';

  @override
  String get receiveUpdatesOnThisDevice => 'इस डिवाइस पर अपडेट पाएँ';

  @override
  String get recentBookings => 'हालिया बुकिंग';

  @override
  String get recentSearches => 'हालिया खोजें';

  @override
  String get recommended => 'सुझाया गया';

  @override
  String get records => 'रिकॉर्ड';

  @override
  String get recurrence => 'दोहराव';

  @override
  String get recurringBooking => 'आवर्ती बुकिंग';

  @override
  String get repeatOn => 'इन दिनों दोहराएँ';

  @override
  String get repeatFor => 'इतने समय तक दोहराएँ';

  @override
  String get recurringPriceDetails => 'आवर्ती बुकिंग की कीमत का ब्योरा';

  @override
  String get redo => 'फिर से करें';

  @override
  String get refundCancellationAndCustomerBookingGuidelines =>
      'रिफ़ंड, रद्दीकरण और ग्राहक बुकिंग दिशानिर्देश';

  @override
  String get refundCancellationPolicy => 'रिफ़ंड / रद्दीकरण नीति';

  @override
  String get refundCancellationPolicyCompact => 'रिफ़ंड/रद्दीकरण नीति';

  @override
  String get refundCancellationPolicyAndFutsalRules =>
      'रिफ़ंड/रद्दीकरण नीति और वेन्यू नियम।';

  @override
  String get refundableSecurityDeposit => 'वापसी योग्य सिक्योरिटी डिपॉज़िट';

  @override
  String get registrationNumberExample => 'REG-2026-00123';

  @override
  String get registrationNumber => 'रजिस्ट्रेशन नंबर';

  @override
  String get reject => 'अस्वीकार करें';

  @override
  String get rejected => 'अस्वीकृत';

  @override
  String get rememberMe => 'मुझे याद रखें';

  @override
  String get remindersBeforeYourMatchesStart =>
      'मैच शुरू होने से पहले रिमाइंडर';

  @override
  String get remove => 'हटाएँ';

  @override
  String get removeFileConfirmationPrefix =>
      'क्या आप वाकई इसे हटाना चाहते हैं: ';

  @override
  String get removeDocument => 'दस्तावेज़ हटाएँ';

  @override
  String get removeFromMediaLibrary => 'मीडिया लाइब्रेरी से हटाएँ?';

  @override
  String get removePlayer => 'खिलाड़ी हटाएँ?';

  @override
  String get removeRequest => 'यह मैच हटाएँ?';

  @override
  String get removeRequestAction => 'अनुरोध हटाएँ';

  @override
  String get requestDeleted => 'प्रतिद्वंद्वी अनुरोध हटा दिया गया।';

  @override
  String get courtFeeNotSetYet => 'अभी तय नहीं';

  @override
  String get requestPublished => 'प्रतिद्वंद्वी अनुरोध प्रकाशित हो गया।';

  @override
  String get renameTeam => 'टीम का नाम बदलें';

  @override
  String get rentalServices => 'किराया सेवाएँ';

  @override
  String get renterName => 'किरायेदार का नाम';

  @override
  String get repeats => 'दोहराव';

  @override
  String get replaceDocument => 'दस्तावेज़ बदलें';

  @override
  String get replaceThisRejectedDocument => 'इस अस्वीकृत दस्तावेज़ को बदलें';

  @override
  String get reply => 'जवाब दें';

  @override
  String get requests => 'मैच';

  @override
  String get requireAdvancePayment => 'एडवांस भुगतान ज़रूरी';

  @override
  String get requirementAndCollectionAmount => 'आवश्यकता और वसूली राशि';

  @override
  String get requirementAndCollectionPercentage => 'आवश्यकता और वसूली प्रतिशत।';

  @override
  String get resendOtpFailedPleaseTryAgain =>
      'OTP दोबारा भेजना विफल रहा। कृपया फिर से कोशिश करें।';

  @override
  String get resendOtp => 'OTP दोबारा भेजें';

  @override
  String get resetPassword => 'पासवर्ड रीसेट करें';

  @override
  String get reset => 'रीसेट';

  @override
  String get resetOnboarding => 'ऑनबोर्डिंग रीसेट करें';

  @override
  String get resetToDefaultTemplate => 'डिफ़ॉल्ट टेम्पलेट पर रीसेट करें';

  @override
  String get resolving => 'ढूँढ रहे हैं...';

  @override
  String get response => 'जवाब';

  @override
  String get retry => 'फिर कोशिश करें';

  @override
  String get revenue => 'आय';

  @override
  String get reviewFacilitiesBeforeBooking =>
      'बुक करने से पहले सुविधाएँ देखें।';

  @override
  String get reviewYourBooking => 'अपनी बुकिंग जाँचें';

  @override
  String get viewDetails => 'विवरण देखें';

  @override
  String get reviews => 'रिव्यू';

  @override
  String get requestEdit => 'बदलाव का अनुरोध';

  @override
  String get requestDelete => 'हटाने का अनुरोध';

  @override
  String get requestEditTitle => 'बदलाव का अनुरोध करें';

  @override
  String get requestDeleteTitle => 'हटाने का अनुरोध करें';

  @override
  String get requestEditSubtitle =>
      'इसकी जगह आने वाले शब्द और वजह लिखें। कोई भी बदलाव होने से पहले सुपर एडमिन आपके अनुरोध की समीक्षा करेंगे।';

  @override
  String get requestDeleteSubtitle =>
      'सुपर एडमिन को बताएँ कि यह रिव्यू क्यों हटाया जाना चाहिए — जैसे अपमानजनक या आपत्तिजनक शब्द। हटने से पहले वे इसे मंज़ूरी देंगे।';

  @override
  String get reason => 'वजह';

  @override
  String get updatedReview => 'सुझाए गए शब्द';

  @override
  String get updatedReviewHint => 'यह रिव्यू कैसा होना चाहिए?';

  @override
  String get updatedReviewRequired => 'कृपया अपने सुझाए गए शब्द लिखें।';

  @override
  String get reasonHint => 'अपनी वजह लिखें...';

  @override
  String get reasonRequired => 'कृपया वजह दर्ज करें।';

  @override
  String get submitRequest => 'अनुरोध भेजें';

  @override
  String get reviewRequestSubmitted =>
      'आपका अनुरोध सुपर एडमिन को भेज दिया गया है।';

  @override
  String get rs1200 => 'Rs. 1200';

  @override
  String get rulesToFollowAtThisVenue => 'इस वेन्यू पर पालन किए जाने वाले नियम';

  @override
  String get save => 'सेव करें';

  @override
  String get saveChanges => 'बदलाव सेव करें';

  @override
  String get saveEquipment => 'उपकरण सेव करें';

  @override
  String get savePricing => 'कीमत सेव करें';

  @override
  String get sayHelloAndStartTheConversation =>
      'हैलो कहें और बातचीत शुरू करें।';

  @override
  String get searchByNameOrEmail => 'नाम या ईमेल से खोजें';

  @override
  String get searchConversations => 'बातचीत खोजें';

  @override
  String get searchVenuesCourtsOrLocation => 'वेन्यू, कोर्ट या लोकेशन खोजें';

  @override
  String get select => 'चुनें';

  @override
  String get selectACategory => 'श्रेणी चुनें';

  @override
  String get selectACourt => 'कोर्ट चुनें';

  @override
  String get selectATimeSlotToSeePrices =>
      'कीमतें देखने के लिए टाइम स्लॉट चुनें।';

  @override
  String get selectAVenue => 'वेन्यू चुनें';

  @override
  String get selectDate => 'तारीख चुनें';

  @override
  String get selectDateAndTime => 'तारीख और समय चुनें';

  @override
  String get selectMatchDateTime => 'मैच की तारीख और समय चुनें';

  @override
  String get selectDateOfBirth => 'जन्मतिथि चुनें';

  @override
  String get selectEquipment => 'उपकरण चुनें';

  @override
  String get selectEquipmentType => 'उपकरण का प्रकार चुनें';

  @override
  String get selectGender => 'लिंग चुनें';

  @override
  String get selectPlayerOrVendor => 'खिलाड़ी या वेंडर चुनें';

  @override
  String get selectStatus => 'स्थिति चुनें';

  @override
  String get selectTheValueAddedServicesPlayersCanExpectOnBookingDays =>
      'बुकिंग के दिन खिलाड़ियों को मिलने वाली अतिरिक्त सेवाएँ चुनें।';

  @override
  String get selectTime => 'समय चुनें';

  @override
  String get selectYourTeam => 'अपनी टीम चुनें';

  @override
  String get selected => 'चुना गया';

  @override
  String get selectedLocation => 'चुनी गई लोकेशन';

  @override
  String get sendOpponentRequest => 'प्रतिद्वंद्वी अनुरोध भेजें';

  @override
  String get setDefaultWeekendHolidayAndDiscountPrices =>
      'डिफ़ॉल्ट, वीकेंड, छुट्टी और डिस्काउंट कीमतें तय करें।';

  @override
  String get settings => 'सेटिंग्स';

  @override
  String get shareCurrentLocation => 'मौजूदा लोकेशन शेयर करें';

  @override
  String get shareIsNotAvailableForThisVenue =>
      'इस वेन्यू के लिए शेयर उपलब्ध नहीं है।';

  @override
  String get signOut => 'साइन आउट';

  @override
  String get slotLabel => 'स्लॉट लेबल';

  @override
  String get slotPricing => 'स्लॉट की कीमत';

  @override
  String get slotSchedule => 'स्लॉट शेड्यूल';

  @override
  String get slotsAndPayments => 'स्लॉट और भुगतान';

  @override
  String get slotsUnavailable => 'स्लॉट उपलब्ध नहीं';

  @override
  String get slug => 'स्लग';

  @override
  String get somethingWentWrong => 'कुछ गलत हो गया';

  @override
  String get venueSlugMissing =>
      'यह वेन्यू अभी संपादित नहीं किया जा सकता। कृपया इसे वेन्यू सूची से फिर से खोलें।';

  @override
  String get specialDaysForPricingAndBookingAvailability =>
      'कीमत और बुकिंग उपलब्धता के लिए खास दिन';

  @override
  String get standard => 'स्टैंडर्ड';

  @override
  String get start => 'शुरू करें';

  @override
  String get startAConversationFirstThenCreateAGroupFromIt =>
      'पहले बातचीत शुरू करें, फिर उससे ग्रुप बनाएँ।';

  @override
  String get startRental => 'किराया शुरू करें';

  @override
  String get startTime => 'शुरू होने का समय';

  @override
  String get started => 'शुरू हुआ';

  @override
  String get starter => 'स्टार्टर';

  @override
  String get status => 'स्थिति';

  @override
  String get statusMix => 'स्थिति का मिश्रण';

  @override
  String get stepBreakdown => 'चरणों का ब्योरा';

  @override
  String get storeSettings => 'स्टोर सेटिंग्स';

  @override
  String get streetCityArea => 'सड़क, शहर, इलाका';

  @override
  String get strikethrough => 'स्ट्राइकथ्रू';

  @override
  String get subtotal => 'उप-योग';

  @override
  String get support => 'सहायता';

  @override
  String get supportRefunds => 'रिफ़ंड की सुविधा';

  @override
  String get chooseHowTheAppLooks => 'चुनें कि ऐप कैसा दिखे';

  @override
  String get tapTheHeartOnAVenueToSaveItHereForQuickBooking =>
      'जल्दी बुकिंग के लिए किसी वेन्यू पर दिल पर टैप करके उसे यहाँ सेव करें।';

  @override
  String get tapToPickLocationOnMap => 'मैप पर लोकेशन चुनने के लिए टैप करें';

  @override
  String get tapToPickOnMap => 'मैप पर चुनने के लिए टैप करें';

  @override
  String get tapToUploadShopLogo => 'दुकान का लोगो अपलोड करने के लिए टैप करें';

  @override
  String get tax => 'टैक्स';

  @override
  String get teamOptions => 'टीम विकल्प';

  @override
  String get tellCustomersAboutThisCourt =>
      'ग्राहकों को इस कोर्ट के बारे में बताएँ।';

  @override
  String get tellCustomersAboutThisCourtSubtitle =>
      'ग्राहकों को इस कोर्ट के बारे में बताएँ';

  @override
  String get tellCustomersAboutYourFutsal =>
      'ग्राहकों को अपने वेन्यू के बारे में बताएँ।';

  @override
  String get tellCustomersAboutYourFutsalSubtitle =>
      'ग्राहकों को अपने वेन्यू के बारे में बताएँ';

  @override
  String get text10Steps => '10% के चरण';

  @override
  String get text5v5 => '5v5';

  @override
  String get text97798xxxxxxxx => '+977-98XXXXXXXX';

  @override
  String get text98xxxxxxxx => '98XXXXXXXX';

  @override
  String get text9xxXxxxxxx => '9XX-XXXXXXX';

  @override
  String get textColor => 'टेक्स्ट का रंग';

  @override
  String get thanksIWillConfirmTheTeamShortly =>
      'धन्यवाद, मैं जल्द ही टीम कन्फ़र्म करूँगा।';

  @override
  String get thereAreNoFutsalVenuesToShowRightNow =>
      'अभी दिखाने के लिए कोई फुटसल वेन्यू नहीं है।';

  @override
  String get thereAreNoNewPeopleAvailableToAddInThisGroup =>
      'इस ग्रुप में जोड़ने के लिए कोई नया व्यक्ति उपलब्ध नहीं है।';

  @override
  String get thisDocumentIsLockedWhileUnderReviewItCanBeRepla3c137b54 =>
      'समीक्षा के दौरान यह दस्तावेज़ लॉक है। इसे रिजेक्ट होने के बाद ही बदला जा सकता है।';

  @override
  String get thisDocumentWasRejectedPleaseRemoveItAndAddANewC30fa5f11 =>
      'यह दस्तावेज़ रिजेक्ट हो गया। कृपया इसे हटाकर नया, सुधारा हुआ दस्तावेज़ जोड़ें।';

  @override
  String get thisMessageWillBePermanentlyRemovedFromTheConversation =>
      'यह मैसेज बातचीत से हमेशा के लिए हटा दिया जाएगा।';

  @override
  String get time => 'समय';

  @override
  String get timeSlots => 'टाइम स्लॉट';

  @override
  String get timeSlotsWithPricingAndPaymentOptions =>
      'कीमत और पेमेंट विकल्पों के साथ टाइम स्लॉट।';

  @override
  String get titleContactsLocationAmenitiesAndFeatures =>
      'टाइटल, संपर्क, लोकेशन, सुविधाएँ और फ़ीचर।';

  @override
  String get titlePhoneAndEmail => 'टाइटल, फ़ोन और ईमेल।';

  @override
  String get toDate => 'तारीख तक';

  @override
  String get today => 'आज';

  @override
  String get topCategory => 'टॉप कैटेगरी';

  @override
  String get topVenue => 'टॉप वेन्यू';

  @override
  String get total => 'कुल';

  @override
  String get totalBooking => 'कुल बुकिंग';

  @override
  String get totalBookings => 'कुल बुकिंग';

  @override
  String get totalEarning => 'कुल कमाई';

  @override
  String get totalExpenses => 'कुल खर्च';

  @override
  String get totalQuantityInStock => 'स्टॉक में कुल मात्रा';

  @override
  String get tournamentsEventsOrPromotionalMoments =>
      'टूर्नामेंट, इवेंट या प्रमोशनल पल।';

  @override
  String get transactionHistory => 'ट्रांज़ैक्शन हिस्ट्री';

  @override
  String get trustedVenues => 'भरोसेमंद वेन्यू';

  @override
  String get tryAdjustingOrClearingYourFilters =>
      'अपने फ़िल्टर बदलकर या हटाकर देखें।';

  @override
  String get tryAgain => 'फिर से कोशिश करें';

  @override
  String get trySearchingWithAnotherNameOrEmail =>
      'किसी दूसरे नाम या ईमेल से खोजकर देखें।';

  @override
  String get typing => 'टाइप कर रहे हैं…';

  @override
  String get unableToLoadVenues => 'वेन्यू लोड नहीं हो सके';

  @override
  String get unableToLoadBookings => 'बुकिंग लोड नहीं हो सकीं';

  @override
  String get unableToLoadWishlist => 'विशलिस्ट लोड नहीं हो सकी';

  @override
  String get underReview => 'समीक्षा में';

  @override
  String get unarchive => 'अनआर्काइव';

  @override
  String get unblock => 'अनब्लॉक';

  @override
  String get unmute => 'अनम्यूट';

  @override
  String get underline => 'अंडरलाइन';

  @override
  String get undo => 'पहले जैसा करें';

  @override
  String get units => 'यूनिट';

  @override
  String get update => 'अपडेट';

  @override
  String get updatePassword => 'पासवर्ड अपडेट करें';

  @override
  String get updatePricingForThisSlot => 'इस स्लॉट की कीमत अपडेट करें';

  @override
  String get offerADiscountOnThisSlot => 'इस स्लॉट पर छूट दें';

  @override
  String get discountStarts => 'छूट शुरू';

  @override
  String get discountEnds => 'छूट खत्म';

  @override
  String get anyTime => 'कभी भी';

  @override
  String get discountEndMustFollowStart =>
      'छूट शुरू होने के बाद ही खत्म होनी चाहिए।';

  @override
  String get discountNeedsTypeAndValue =>
      'छूट का प्रकार चुनें और राशि डालें, या छूट बंद करें।';

  @override
  String get discountValueMustBePositive => 'शून्य से ज़्यादा छूट राशि डालें।';

  @override
  String get discountPercentTooHigh =>
      'प्रतिशत छूट 100% से ज़्यादा नहीं हो सकती।';

  @override
  String get upgradeToVendor => 'वेंडर में अपग्रेड करें';

  @override
  String get upload => 'अपलोड';

  @override
  String get uploadDocument => 'दस्तावेज़ अपलोड करें';

  @override
  String get uploadMedia => 'मीडिया अपलोड करें?';

  @override
  String get uploadPaymentReceipt => 'पेमेंट रसीद अपलोड करें';

  @override
  String get uploadPhotosAndMemories => 'फ़ोटो और यादें अपलोड करें';

  @override
  String get uploadRegistrationPanLicenseAndRelatedDocuments =>
      'रजिस्ट्रेशन, PAN, लाइसेंस और संबंधित दस्तावेज़ अपलोड करें।';

  @override
  String get uploadThePrimaryCoverImageForYourFutsalListing =>
      'अपनी वेन्यू लिस्टिंग की मुख्य कवर इमेज अपलोड करें।';

  @override
  String get uploadTheQrUsedToCollectAdvancePayment =>
      'एडवांस पेमेंट लेने के लिए इस्तेमाल होने वाला QR अपलोड करें।';

  @override
  String get uploadTheQrUsedToCollectAdvancePayments =>
      'एडवांस पेमेंट लेने के लिए इस्तेमाल होने वाला QR अपलोड करें';

  @override
  String get uploadYourFutsalBusinessMediaAndDocuments =>
      'अपने वेन्यू बिज़नेस के मीडिया और दस्तावेज़ अपलोड करें।';

  @override
  String get use8Characters => '8+ अक्षर इस्तेमाल करें';

  @override
  String get passwordMustDifferFromCurrent =>
      'कम से कम 8 अक्षर इस्तेमाल करें, जो आपके मौजूदा पासवर्ड से अलग हो।';

  @override
  String get useFaceIdOrFingerprintToSignIn =>
      'साइन इन करने के लिए Face ID या फ़िंगरप्रिंट इस्तेमाल करें';

  @override
  String get useSeparateCourtMediaToShowConditionLayoutAndEvec64b5 =>
      'फुटसल-लेवल गैलरी में मिलाए बिना कोर्ट की हालत, लेआउट और इवेंट दिखाने के लिए अलग कोर्ट मीडिया इस्तेमाल करें।';

  @override
  String get vendor => 'वेंडर';

  @override
  String get vendorOnboarding => 'वेंडर ऑनबोर्डिंग';

  @override
  String get venue => 'वेन्यू';

  @override
  String get venueActions => 'वेन्यू एक्शन';

  @override
  String get venueAmenitiesAndKeyFeatures =>
      'वेन्यू की सुविधाएँ और मुख्य फ़ीचर।';

  @override
  String get venueIdIsMissingForCourtAvailability =>
      'कोर्ट उपलब्धता के लिए वेन्यू ID मौजूद नहीं है।';

  @override
  String get venueIdIsMissingForSlotAvailability =>
      'स्लॉट उपलब्धता के लिए वेन्यू ID मौजूद नहीं है।';

  @override
  String get venueIdentityAndContactDetails =>
      'वेन्यू की पहचान और संपर्क विवरण';

  @override
  String get venueLevelPhotosForTheListing =>
      'लिस्टिंग के लिए वेन्यू-लेवल फ़ोटो।';

  @override
  String get venueRulesAndPlayerConductDetails =>
      'वेन्यू के नियम और खिलाड़ी आचरण विवरण';

  @override
  String get venues => 'वेन्यू';

  @override
  String get view => 'देखें';

  @override
  String get viewAll => 'सभी देखें';

  @override
  String get viewFullScreen => 'फ़ुल स्क्रीन में देखें';

  @override
  String get download => 'डाउनलोड';

  @override
  String get saveQrCode => 'QR कोड सेव करें';

  @override
  String get dontShowAgain => 'फिर से न दिखाएँ';

  @override
  String get playerGuides => 'खिलाड़ी';

  @override
  String get vendorGuides => 'वेंडर';

  @override
  String get learnTheBasics => 'बुनियादी बातें सीखें';

  @override
  String get runYourVenue => 'अपना वेन्यू चलाएँ';

  @override
  String get playerVideosSubtitle =>
      'कोर्ट बुक करने, पेमेंट करने और विरोधी टीम ढूँढने पर छोटे वीडियो।';

  @override
  String get vendorVideosSubtitle =>
      'अपना वेन्यू, कोर्ट और बुकिंग सेट अप करने पर छोटे वीडियो।';

  @override
  String get moreVideos => 'और वीडियो';

  @override
  String get upNext => 'आगे';

  @override
  String get watchOnYouTube => 'YouTube पर देखें';

  @override
  String get couldNotLoadVideos => 'वीडियो लोड नहीं हो सके।';

  @override
  String get couldNotParseVideosFromServer =>
      'सर्वर से वीडियो पढ़े नहीं जा सके।';

  @override
  String get startHere => 'यहाँ से शुरू करें';

  @override
  String get noVideosYet => 'अभी कोई वीडियो नहीं';

  @override
  String get noVideosYetMessage =>
      'ऐप इस्तेमाल करने के वीडियो गाइड यहाँ दिखेंगे।';

  @override
  String get swipeForMoreQrs => 'और QR के लिए स्वाइप करें';

  @override
  String get downloadingAttachment => 'डाउनलोड हो रहा है…';

  @override
  String get attachmentSaved => 'आपके डिवाइस में सेव हो गया।';

  @override
  String get attachmentSavedToGallery => 'आपकी गैलरी में सेव हो गया।';

  @override
  String get attachmentSavedToFiles => 'आपके Downloads में सेव हो गया।';

  @override
  String get attachmentSavePermissionDenied =>
      'यह फ़ाइल डिवाइस में सेव करने के लिए फ़ोटो एक्सेस की अनुमति दें।';

  @override
  String get attachmentDownloadFailed =>
      'फ़ाइल डाउनलोड नहीं हो सकी। अपना कनेक्शन जाँचें और फिर से कोशिश करें।';

  @override
  String get attachmentUnavailable => 'डाउनलोड करने के लिए कोई फ़ाइल नहीं है।';

  @override
  String get openAttachment => 'फ़ाइल खोलें';

  @override
  String get proofIsAFile =>
      'यह प्रूफ़ इमेज के बजाय फ़ाइल के रूप में जमा किया गया था।';

  @override
  String get weKeepRefiningTheAppForSmootherPlayPlanning =>
      'खेल की प्लानिंग आसान बनाने के लिए हम ऐप को लगातार बेहतर करते रहते हैं।';

  @override
  String get weWillSendAVerificationCodeToThisEmail =>
      'हम इस ईमेल पर वेरिफ़िकेशन कोड भेजेंगे।';

  @override
  String get website => 'वेबसाइट';

  @override
  String get websiteOrSocialMediaLink => 'वेबसाइट या सोशल मीडिया लिंक';

  @override
  String get weekendAndClosures => 'वीकेंड और बंद दिन';

  @override
  String get weekendDays => 'वीकेंड के दिन';

  @override
  String get weekendHolidayAndDiscountPricing =>
      'वीकेंड, छुट्टी और छूट की कीमत';

  @override
  String get weekendHolidaysAndClosures => 'वीकेंड, छुट्टियाँ और बंद दिन';

  @override
  String get weekendPrice => 'वीकेंड कीमत';

  @override
  String get whereDoYouWantToPlay => 'आप कहाँ खेलना चाहते हैं?';

  @override
  String get winnerPays => 'जीतने वाली टीम भुगतान करेगी';

  @override
  String get wishlist => 'विशलिस्ट';

  @override
  String get yakStackSolution => 'Yak Stack Solution';

  @override
  String get youBlockedThisUserUnblockThemToSendMessages =>
      'आपने इस यूज़र को ब्लॉक किया है। मैसेज भेजने के लिए उन्हें अनब्लॉक करें।';

  @override
  String get youCanUseEitherUploadedFileOrLogoUrlOwnerWillBeA12d1d437 =>
      'आप अपलोड की गई फ़ाइल या लोगो URL में से कोई एक इस्तेमाल कर सकते हैं। ओनर लॉग इन किए गए AdminUser से अपने-आप तय होगा।';

  @override
  String get youExampleCom => 'you@example.com';

  @override
  String get yourAccountAndBookingInformationStayProtected =>
      'आपके अकाउंट और बुकिंग की जानकारी सुरक्षित रहती है।';

  @override
  String get yourName => 'आपका नाम';

  @override
  String get yourTeam => 'आपकी टीम';

  @override
  String get yourVenues => 'आपके स्पोर्ट्स वेन्यू';

  @override
  String get accountType => 'अकाउंट का प्रकार';

  @override
  String get address => 'पता';

  @override
  String get amenitiesNotes => 'सुविधाओं से जुड़े नोट्स';

  @override
  String get backToSignIn => 'साइन इन पर वापस जाएँ';

  @override
  String get basicPriceRequired => 'बेस कीमत *';

  @override
  String get bookingAdvanceLimitDays => 'एडवांस बुकिंग सीमा (दिन) *';

  @override
  String get cancellationWindowHours => 'कैंसिल करने की समय-सीमा (घंटे)';

  @override
  String get category => 'कैटेगरी';

  @override
  String get city => 'शहर *';

  @override
  String get confirmNewPassword => 'नया पासवर्ड कन्फ़र्म करें';

  @override
  String get confirmPassword => 'पासवर्ड कन्फ़र्म करें';

  @override
  String get contactEmail => 'संपर्क ईमेल *';

  @override
  String get contactPhone => 'संपर्क फ़ोन *';

  @override
  String get country => 'देश *';

  @override
  String get couponCode => 'कूपन कोड';

  @override
  String get courtNameTitleCase => 'कोर्ट का नाम';

  @override
  String get currentPassword => 'मौजूदा पासवर्ड';

  @override
  String get depositNprOptional => 'डिपॉज़िट (NPR, वैकल्पिक)';

  @override
  String get descriptionRequired => 'विवरण *';

  @override
  String get displayName => 'डिस्प्ले नाम';

  @override
  String get emailAddressSentenceCase => 'ईमेल पता';

  @override
  String get establishedYearRequired => 'स्थापना वर्ष *';

  @override
  String get exactLocationRequired => 'सटीक लोकेशन *';

  @override
  String get fullName => 'पूरा नाम';

  @override
  String get fullNameSentenceCase => 'पूरा नाम';

  @override
  String get futsalNameRequired => 'फुटसल का नाम *';

  @override
  String get futsalSlug => 'फुटसल स्लग *';

  @override
  String get gender => 'लिंग';

  @override
  String get groupName => 'ग्रुप का नाम';

  @override
  String get hourlyRateNpr => 'प्रति घंटा दर (NPR)';

  @override
  String get hours => 'घंटे';

  @override
  String get hoursLowercase => 'घंटे';

  @override
  String get houseRules => 'हाउस रूल्स *';

  @override
  String get item => 'आइटम';

  @override
  String get name => 'नाम';

  @override
  String get newPassword => 'नया पासवर्ड';

  @override
  String get aNewCodeIsOnItsWay => 'नया कोड भेजा जा रहा है।';

  @override
  String get enterTheDigitCodeToContinue =>
      'आगे बढ़ने के लिए अपने ईमेल पर भेजा गया कोड डालें।';

  @override
  String get reEnterYourNewPassword => 'नया पासवर्ड फिर से डालें';

  @override
  String get wait => 'रुकें';

  @override
  String get password => 'पासवर्ड';

  @override
  String get passwordIsRequired => 'पासवर्ड ज़रूरी है';

  @override
  String get passwordMustBeAtLeast8Characters =>
      'पासवर्ड कम से कम 8 अक्षर का होना चाहिए';

  @override
  String get passwordResetSuccessfully => 'पासवर्ड सफलतापूर्वक रीसेट हो गया।';

  @override
  String get passwordsDoNotMatch => 'पासवर्ड मेल नहीं खाते';

  @override
  String get pleaseConfirmYourNewPassword =>
      'कृपया अपना नया पासवर्ड कन्फ़र्म करें';

  @override
  String get phone => 'फ़ोन';

  @override
  String get phoneNumberSentenceCase => 'फ़ोन नंबर';

  @override
  String get quantity => 'मात्रा';

  @override
  String get registrationNumberOptional => 'रजिस्ट्रेशन नंबर (वैकल्पिक)';

  @override
  String get rememberPassword => 'पासवर्ड याद आ गया?';

  @override
  String get searchExactPlace => 'सटीक जगह खोजें';

  @override
  String get searchMembers => 'सदस्य खोजें';

  @override
  String get shopLogoUrl => 'शॉप लोगो URL';

  @override
  String get totalUnits => 'कुल यूनिट';

  @override
  String get type => 'प्रकार';

  @override
  String get url => 'URL';

  @override
  String get cloudinaryImageUrlExample =>
      'https://res.cloudinary.com/demo/image/upload/sample.jpg';

  @override
  String get hamroFutsalWebsiteUrl => 'https://hamrofutsal.com';

  @override
  String get hamroFutsalWebsiteUrlWithTrailingSlash =>
      'https://hamrofutsal.com/';

  @override
  String get mute => 'म्यूट';

  @override
  String get urlExample => 'https://example.com';

  @override
  String get venueId => 'वेन्यू ID';

  @override
  String get websiteOptional => 'वेबसाइट (वैकल्पिक)';

  @override
  String get bookingConfirmed => 'बुकिंग कन्फ़र्म हो गई';

  @override
  String get bookingConfirmedNotification =>
      'Goal Arena में आपकी 7:00 PM की बुकिंग कन्फ़र्म हो गई है।';

  @override
  String get earlier => 'पहले';

  @override
  String get markAllAsRead => 'सभी को पढ़ा हुआ मार्क करें';

  @override
  String get markAsRead => 'पढ़ा हुआ मार्क करें';

  @override
  String get markAsUnread => 'बिना पढ़ा मार्क करें';

  @override
  String get justNow => 'अभी-अभी';

  @override
  String get matchReminder => 'मैच रिमाइंडर';

  @override
  String get matchReminderNotification =>
      'आपका मैच 2 घंटे में Riverside Futsal पर शुरू होगा।';

  @override
  String get newMessage => 'नया मैसेज';

  @override
  String get newMessageNotification =>
      'सुमन ने कल के मैच के बारे में आपको मैसेज भेजा।';

  @override
  String get noNotificationsYet => 'अभी कोई नोटिफ़िकेशन नहीं';

  @override
  String get noUnreadNotifications => 'कोई बिना पढ़ा नोटिफ़िकेशन नहीं';

  @override
  String get notificationsWillAppearHere => 'ज़रूरी अपडेट आने पर यहाँ दिखेंगे।';

  @override
  String get oneHourAgo => '1 घंटा पहले';

  @override
  String get opponentRequestNotification =>
      'Kathmandu Strikers आपकी टीम के खिलाफ़ खेलना चाहती है।';

  @override
  String get opponentRequestReceived => 'विरोधी टीम का अनुरोध मिला';

  @override
  String get paymentReceived => 'पेमेंट मिल गया';

  @override
  String get paymentReceivedNotification =>
      'NPR 1,500 का पेमेंट सफलतापूर्वक मिल गया।';

  @override
  String get twentyMinutesAgo => '20 मिनट पहले';

  @override
  String get twoDaysAgo => '2 दिन पहले';

  @override
  String get twoMinutesAgo => '2 मिनट पहले';

  @override
  String get unread => 'बिना पढ़े';

  @override
  String get weekendOffer => 'वीकेंड ऑफ़र';

  @override
  String get weekendOfferNotification =>
      'इस वीकेंड कोई भी सुबह का स्लॉट बुक करें और 15% बचाएँ।';

  @override
  String get yesterday => 'कल';

  @override
  String get youHaveReadEveryNotification =>
      'आपने सभी नोटिफ़िकेशन पढ़ लिए हैं। बढ़िया!';

  @override
  String get bookingPaymentsWillAppearHere =>
      'आपकी बुकिंग से जुड़े पेमेंट यहाँ दिखेंगे।';

  @override
  String get futsalEarnings => 'फुटसल कमाई';

  @override
  String get moneyPaidForBookings => 'बुकिंग के लिए चुकाई गई राशि';

  @override
  String get moneyReceivedFromBookings => 'बुकिंग से मिली राशि';

  @override
  String get noTransactionsFound => 'कोई ट्रांज़ैक्शन नहीं मिला';

  @override
  String get noTransactionsYet => 'अभी कोई ट्रांज़ैक्शन नहीं';

  @override
  String get paid => 'भुगतान हुआ';

  @override
  String get pendingAmount => 'बकाया राशि';

  @override
  String get playerPayments => 'खिलाड़ी पेमेंट';

  @override
  String get refunded => 'रिफ़ंड हुआ';

  @override
  String get refunds => 'रिफ़ंड';

  @override
  String get searchTransactions => 'ट्रांज़ैक्शन खोजें';

  @override
  String get totalEarnings => 'कुल कमाई';

  @override
  String get totalSpent => 'कुल खर्च';

  @override
  String get couldNotLoadTransactionHistory =>
      'ट्रांज़ैक्शन हिस्ट्री लोड नहीं हो सकी';

  @override
  String get totalIn => 'कुल आया';

  @override
  String get totalOut => 'कुल गया';

  @override
  String get netAmount => 'शुद्ध राशि';

  @override
  String get transactions => 'ट्रांज़ैक्शन';

  @override
  String get allTransactions => 'सभी';

  @override
  String get incoming => 'आई राशि';

  @override
  String get outgoing => 'गई राशि';

  @override
  String get commission => 'कमीशन';

  @override
  String get grossAmount => 'सकल';

  @override
  String get netBalance => 'शुद्ध बैलेंस';

  @override
  String get thisWeek => 'इस हफ़्ते';

  @override
  String get thisMonth => 'इस महीने';

  @override
  String get thisYear => 'इस साल';

  @override
  String get allTime => 'अब तक';

  @override
  String get dateRange => 'तारीख सीमा';

  @override
  String get direction => 'दिशा';

  @override
  String get filters => 'फ़िल्टर';

  @override
  String get startDate => 'शुरू की तारीख';

  @override
  String get endDate => 'आखिरी तारीख';

  @override
  String get showTransactions => 'ट्रांज़ैक्शन दिखाएँ';

  @override
  String get pickAStartDateHint => 'सीमा पूरी करने के लिए शुरू की तारीख चुनें';

  @override
  String get pickAnEndDateHint => 'सीमा पूरी करने के लिए आखिरी तारीख चुनें';

  @override
  String get transactionsWillAppearHere =>
      'आपके पेमेंट, रिफ़ंड और पेआउट यहाँ दिखेंगे।';

  @override
  String get vendorRequestSubmitted =>
      'आपका वेंडर अपग्रेड अनुरोध सुपर एडमिन को भेज दिया गया है।';

  @override
  String get vendorRequestAlreadySubmitted =>
      'आप वेंडर बनने का अनुरोध पहले ही कर चुके हैं।';

  @override
  String get authBrandTagline => 'कोर्ट बुक करें। टीम जुटाएँ। खेलें।';

  @override
  String get authBrandSubline =>
      'कोर्ट, बुकिंग और मैच एक ही जगह — खिलाड़ियों और उनके वेन्यू के लिए।';

  @override
  String get authBrandHighlightBook => 'पास के कोर्ट बुक करें';

  @override
  String get authBrandDetailBook =>
      'अपने पास के वेन्यू में खाली स्लॉट और कीमतें देखें।';

  @override
  String get authBrandDetailManage =>
      'हर बुकिंग को एक ही लिस्ट में ट्रैक करें, पेमेंट करें और दोबारा देखें।';

  @override
  String get authBrandDetailPlay =>
      'मैच अनुरोध पोस्ट करें और खेलने के लिए टीम ढूँढें।';

  @override
  String get authHowItWorks => 'यह कैसे काम करता है';

  @override
  String get authStepFindCourt => 'कोर्ट ढूँढें';

  @override
  String get authStepPickSlot => 'स्लॉट चुनें';

  @override
  String get authStepPlay => 'पहुँचें और खेलें';

  @override
  String get authStepListVenue => 'अपना वेन्यू लिस्ट करें';

  @override
  String get authStepSetSlots => 'स्लॉट और कीमतें तय करें';

  @override
  String get authStepGetBooked => 'बुकिंग पाएँ';

  @override
  String get authAlsoInside => 'और भी बहुत कुछ';

  @override
  String get authFeatureLiveSlots => 'लाइव स्लॉट';

  @override
  String get authFeatureOpponents => 'विरोधी टीम मैचिंग';

  @override
  String get authFeatureTeamChat => 'टीम चैट';

  @override
  String get authFeatureRewards => 'रिवॉर्ड';

  @override
  String get authFeatureNepaliCalendar => 'नेपाली कैलेंडर';

  @override
  String get authFeatureWalkIns => 'वॉक-इन बुकिंग';

  @override
  String get authFeatureExpenses => 'खर्च';

  @override
  String get authFeaturePayouts => 'पेआउट';

  @override
  String get authFeatureReports => 'रिपोर्ट';

  @override
  String get authWorksOn => 'फ़ोन · टैबलेट · डेस्कटॉप';

  @override
  String get authBrandHighlightManage => 'अपनी बुकिंग मैनेज करें';

  @override
  String get authBrandHighlightPlay => 'विरोधी टीम को चुनौती दें';

  @override
  String get authPlayerHeadline => 'ज़्यादा खेलें, कम झंझट';

  @override
  String get authPlayerTagline =>
      'कोर्ट ढूँढें, अपनी टीम जुटाएँ और मैदान पर उतरें — एक भी फ़ोन कॉल के बिना।';

  @override
  String get authPlayerHighlightDiscover =>
      'आस-पास के वेन्यू लाइव कीमतों और खाली स्लॉट के साथ देखें';

  @override
  String get authPlayerHighlightBook =>
      'कुछ ही टैप में बुक और पेमेंट करें, फिर सब कुछ एक ही जगह से मैनेज करें';

  @override
  String get authPlayerHighlightCompete =>
      'दूसरी टीमों को चैलेंज करें और हर मैच का हिसाब रखें';

  @override
  String get authVendorHeadline => 'अपने कोर्ट आसानी से भरें';

  @override
  String get authVendorTagline =>
      'अपना वेन्यू लिस्ट करें, चौबीसों घंटे बुकिंग लें और पूरा काम एक ही डैशबोर्ड से चलाएँ।';

  @override
  String get authVendorHighlightList =>
      'फ़ोटो, कीमत और खुलने के समय के साथ अपने कोर्ट लिस्ट करें';

  @override
  String get authVendorHighlightAutomate =>
      'दिन हो या रात, बुकिंग और पेमेंट अपने-आप स्वीकार करें';

  @override
  String get authVendorHighlightInsights =>
      'कमाई, ऑक्यूपेंसी और अपने सबसे अच्छे ग्राहक एक नज़र में देखें';

  @override
  String get updateAvailable => 'अपडेट उपलब्ध है';

  @override
  String get updateRequired => 'अपडेट ज़रूरी है';

  @override
  String get whatsNew => 'नया क्या है';

  @override
  String get updateNow => 'अभी अपडेट करें';

  @override
  String get later => 'बाद में';

  @override
  String get checkForUpdates => 'अपडेट जाँचें';

  @override
  String get checkingForUpdates => 'अपडेट जाँच रहे हैं…';

  @override
  String get seeIfANewerVersionIsAvailable =>
      'देखें कि नया वर्ज़न उपलब्ध है या नहीं';

  @override
  String get youAreOnTheLatestVersion => 'आप लेटेस्ट वर्ज़न पर हैं।';

  @override
  String get updateCheckFailed =>
      'अपडेट जाँच नहीं हो सकी। कृपया अपना कनेक्शन जाँचें और फिर से कोशिश करें।';

  @override
  String get couldNotOpenTheStore =>
      'स्टोर नहीं खुल सका। कृपया स्टोर ऐप से अपडेट करें।';

  @override
  String get updateRequiredToContinue =>
      'Hamro Futsal इस्तेमाल करते रहने के लिए यह अपडेट ज़रूरी है।';

  @override
  String get updateDownloadFailed =>
      'अपडेट डाउनलोड नहीं हो सका। कृपया फिर से कोशिश करें।';

  @override
  String get updateInstallFailed =>
      'अपडेट इंस्टॉल नहीं हो सका। कृपया स्टोर से अपडेट करें।';

  @override
  String get downloadingUpdate => 'अपडेट डाउनलोड हो रहा है…';

  @override
  String get updateDownloaded => 'अपडेट डाउनलोड हो गया';

  @override
  String get restartToInstall => 'इंस्टॉल करने के लिए रीस्टार्ट करें';

  @override
  String get restartNow => 'अभी रीस्टार्ट करें';

  @override
  String get installingUpdate => 'अपडेट इंस्टॉल हो रहा है…';

  @override
  String get updateReadyMessage =>
      'अपडेट तैयार है। इंस्टॉल पूरा करने के लिए ऐप रीस्टार्ट करें।';

  @override
  String get openStore => 'स्टोर खोलें';

  @override
  String get openPlayStore => 'Play Store खोलें';

  @override
  String get openAppStore => 'App Store खोलें';

  @override
  String get newVersionAvailableMessage =>
      'Hamro Futsal का नया वर्ज़न उपलब्ध है। नए फ़ीचर और सुधार पाने के लिए अपडेट करें।';

  @override
  String get forcedUpdateMessage =>
      'Hamro Futsal का यह वर्ज़न अब सपोर्टेड नहीं है। बुकिंग और अपने कोर्ट मैनेज करना जारी रखने के लिए लेटेस्ट वर्ज़न पर अपडेट करें।';

  @override
  String get installedVersion => 'इंस्टॉल किया गया';

  @override
  String get latestVersion => 'लेटेस्ट';

  @override
  String get downloadSize => 'डाउनलोड साइज़';

  @override
  String get updateInBackgroundHint =>
      'अपडेट बैकग्राउंड में डाउनलोड होता है — आप ऐप इस्तेमाल करते रह सकते हैं।';

  @override
  String get rewards => 'रिवॉर्ड';

  @override
  String get myRewards => 'मेरे रिवॉर्ड';

  @override
  String get rewardPoints => 'रिवॉर्ड पॉइंट';

  @override
  String get availablePoints => 'उपलब्ध पॉइंट';

  @override
  String get pointsEarned => 'कमाए गए';

  @override
  String get pointsRedeemed => 'रिडीम किए गए';

  @override
  String get rewardTier => 'टियर';

  @override
  String get rewardHistory => 'रिवॉर्ड हिस्ट्री';

  @override
  String get viewAllRewardHistory => 'सारी गतिविधि देखें';

  @override
  String get recentRewardActivity => 'हाल की गतिविधि';

  @override
  String get generateCoupon => 'कूपन बनाएँ';

  @override
  String get generatingCoupon => 'कूपन बन रहा है…';

  @override
  String get couponGenerated => 'कूपन बन गया';

  @override
  String get copyCode => 'कोड कॉपी करें';

  @override
  String get codeCopied => 'कूपन कोड कॉपी हो गया';

  @override
  String get rewardCouponReady =>
      'आपका कूपन तैयार है। छूट पाने के लिए इसे चेकआउट पर लगाएँ।';

  @override
  String get rewardProgrammeNote =>
      'हर पूरी हुई बुकिंग पर पॉइंट कमाएँ और उन्हें डिस्काउंट कूपन में बदलें।';

  @override
  String get noRewardPointsYet => 'अभी तक कोई पॉइंट नहीं';

  @override
  String get noRewardPointsYetMessage =>
      'रिवॉर्ड पॉइंट कमाना शुरू करने के लिए एक बुकिंग पूरी करें।';

  @override
  String get noRewardHistory => 'कोई रिवॉर्ड गतिविधि नहीं';

  @override
  String get noRewardHistoryMessage =>
      'आपके कमाए और रिडीम किए गए पॉइंट यहाँ दिखेंगे।';

  @override
  String get pleaseSelectTimeSlot =>
      'जारी रखने के लिए कृपया अपना पसंदीदा टाइम स्लॉट चुनें।';

  @override
  String get couldNotLoadRewards =>
      'आपके रिवॉर्ड लोड नहीं हो सके। कृपया फिर से कोशिश करें।';

  @override
  String get couldNotLoadRewardHistory =>
      'आपकी रिवॉर्ड हिस्ट्री लोड नहीं हो सकी। कृपया फिर से कोशिश करें।';

  @override
  String get couldNotGenerateRewardCoupon =>
      'अभी कूपन नहीं बन सका। कृपया फिर से कोशिश करें।';

  @override
  String get needMorePointsToRedeem => 'रिडीम करने के लिए और पॉइंट चाहिए';

  @override
  String get rewardPointsExpiring => 'पॉइंट की समाप्ति तिथि';

  @override
  String get pressBackAgainToLeaveRequest =>
      'यह रिक्वेस्ट छोड़ने के लिए फिर से बैक दबाएँ।';

  @override
  String get checkout => 'चेकआउट';

  @override
  String get transactionId => 'ट्रांज़ैक्शन ID';

  @override
  String get paymentDescriptionHint => 'जैसे 9KX2M7QF1042';

  @override
  String get paymentDescriptionHelp =>
      'वेन्यू आपके पेमेंट का मिलान इसी से करता है, इसलिए ट्रांज़ैक्शन ID ठीक वैसे ही लिखें जैसे आपकी रसीद पर है।';

  @override
  String get paymentDescriptionRequired => 'कृपया अपनी ट्रांज़ैक्शन ID दें।';

  @override
  String get amountDueNow => 'अभी देय';

  @override
  String get paymentAndProof => 'पेमेंट और प्रूफ़';

  @override
  String get priceSummary => 'कीमत सारांश';

  @override
  String get changeGroupName => 'ग्रुप का नाम बदलें';

  @override
  String get enterAGroupName => 'ग्रुप का नाम डालें।';

  @override
  String get groupNameTooLong =>
      'ग्रुप का नाम 255 अक्षरों या उससे कम का होना चाहिए।';

  @override
  String get offline => 'ऑफ़लाइन';

  @override
  String get about => 'परिचय';

  @override
  String get groupPhoto => 'ग्रुप फ़ोटो';

  @override
  String get groupInfo => 'ग्रुप जानकारी';

  @override
  String get blocked => 'ब्लॉक किया गया';

  @override
  String get moreOptions => 'और विकल्प';

  @override
  String get leaveGroup => 'ग्रुप छोड़ें';

  @override
  String get leaveGroupQuestion => 'यह ग्रुप छोड़ें?';

  @override
  String get leaveGroupMessage =>
      'आपको इस ग्रुप से मैसेज मिलने बंद हो जाएँगे और यह आपकी चैट से हटा दिया जाएगा।';

  @override
  String get leaving => 'छोड़ रहे हैं…';

  @override
  String get you => 'आप';

  @override
  String get groupMembersSectionHint =>
      'प्रोफ़ाइल देखने के लिए किसी सदस्य पर टैप करें';

  @override
  String get unknownUser => 'अज्ञात यूज़र';

  @override
  String get online => 'ऑनलाइन';

  @override
  String get selectAll => 'सभी चुनें';

  @override
  String get groupFull => 'ग्रुप भर गया है';

  @override
  String get tapANameToAddOrRemoveThem =>
      'जोड़ने या हटाने के लिए नाम पर टैप करें';

  @override
  String get nameTheGroupAndChooseWhoIsInIt =>
      'ग्रुप का नाम रखें और सदस्य चुनें';

  @override
  String get createGroupAction => 'ग्रुप बनाएँ';

  @override
  String get groupMemberLimitReached =>
      'एक ग्रुप में इतने ही सदस्य हो सकते हैं।';

  @override
  String get beginner => 'शुरुआती';

  @override
  String get intermediate => 'मध्यम';

  @override
  String get advanced => 'एडवांस्ड';

  @override
  String get goalkeeper => 'गोलकीपर';

  @override
  String get defender => 'डिफ़ेंडर';

  @override
  String get midfielder => 'मिडफ़ील्डर';

  @override
  String get forward => 'फ़ॉरवर्ड';

  @override
  String get goalkeeperAbbr => 'GK';

  @override
  String get defenderAbbr => 'DF';

  @override
  String get midfielderAbbr => 'MF';

  @override
  String get forwardAbbr => 'FW';

  @override
  String get draft => 'ड्राफ़्ट';

  @override
  String get pendingApproval => 'मंज़ूरी बाकी';

  @override
  String get newLabel => 'नया';

  @override
  String get invitationSent => 'टीमों का जवाब आया';

  @override
  String get accepted => 'स्वीकृत';

  @override
  String get sent => 'भेजा गया';

  @override
  String get expired => 'समाप्त';

  @override
  String get awaitingYourPick => 'आपके चुनाव का इंतज़ार';

  @override
  String get autoRejected => 'नहीं चुनी गई';

  @override
  String get evenSplit => 'बराबर';

  @override
  String get customPercent => 'कस्टम %';

  @override
  String get byTeam => 'टीम के अनुसार';

  @override
  String get byResult => 'नतीजे के अनुसार';

  @override
  String get paidInFull => 'पूरा भुगतान हुआ';

  @override
  String get awaitingPaymentVerification => 'पेमेंट वेरिफ़िकेशन का इंतज़ार';

  @override
  String get partiallyPaid => 'आंशिक भुगतान';

  @override
  String get paymentPending => 'पेमेंट बाकी';

  @override
  String get couldNotParseYourTeams => 'सर्वर से आपकी टीमें पढ़ी नहीं जा सकीं।';

  @override
  String get invalidTeam => 'अमान्य टीम।';

  @override
  String get couldNotParseTeam => 'सर्वर से टीम पढ़ी नहीं जा सकी।';

  @override
  String get couldNotParsePlayerPositions =>
      'सर्वर से खिलाड़ियों की पोज़िशन पढ़ी नहीं जा सकीं।';

  @override
  String get couldNotParseOpponentLevels =>
      'सर्वर से प्रतिद्वंद्वी लेवल पढ़े नहीं जा सके।';

  @override
  String get couldNotReadMatchDetails => 'मैच की जानकारी पढ़ी नहीं जा सकी।';

  @override
  String get couldNotParseMatchDetails =>
      'सर्वर से मैच की जानकारी पढ़ी नहीं जा सकी।';

  @override
  String get couldNotParseOpponentRequests =>
      'सर्वर से प्रतिद्वंद्वी रिक्वेस्ट पढ़ी नहीं जा सकीं।';

  @override
  String get requestCouldNotBeFound => 'वह रिक्वेस्ट नहीं मिली।';

  @override
  String get couldNotParseOpponentRequest =>
      'वह प्रतिद्वंद्वी रिक्वेस्ट पढ़ी नहीं जा सकी।';

  @override
  String get teamNameCannotBeEmpty => 'टीम का नाम खाली नहीं हो सकता।';

  @override
  String get playerNameCannotBeEmpty => 'खिलाड़ी का नाम खाली नहीं हो सकता।';

  @override
  String get invalidMember => 'अमान्य सदस्य।';

  @override
  String get couldNotParseInvitations => 'सर्वर से इनविटेशन पढ़े नहीं जा सके।';

  @override
  String get couldNotParseAcceptedRequest =>
      'सर्वर से स्वीकृत रिक्वेस्ट पढ़ी नहीं जा सकी।';

  @override
  String get couldNotReadRequestAfterAccepting =>
      'स्वीकार करने के बाद रिक्वेस्ट पढ़ी नहीं जा सकी।';

  @override
  String get tomorrow => 'कल';

  @override
  String get conditional => 'शर्त सहित';

  @override
  String get courtFeeNotSetYetMessage => 'कोर्ट फ़ीस अभी तय नहीं है';

  @override
  String percentMySide(int percent) {
    return '$percent% मेरी तरफ़';
  }

  @override
  String yourShareOfCourtFee(String share, String total, int percent) {
    return '$total में से आपका हिस्सा $share ($percent%)';
  }

  @override
  String loserWinnerShares(
    String loserShare,
    int loserPercent,
    String winnerShare,
  ) {
    return 'हारने वाला $loserShare ($loserPercent%) · जीतने वाला $winnerShare';
  }

  @override
  String get matchDetailsNotSavedYet =>
      'मैच की जानकारी अभी सेव नहीं हुई है। एक स्टेप पीछे जाकर फिर से कोशिश करें।';

  @override
  String get requestNotOpenedOnServerYet =>
      'यह रिक्वेस्ट अभी सर्वर पर नहीं खुली है। पीछे जाकर पहले मैच की जानकारी सेव करें।';

  @override
  String get invitationMissingId =>
      'उस इनविटेशन में id नहीं है — रिफ़्रेश करके फिर से कोशिश करें।';

  @override
  String get noPlayersYet => 'अभी तक कोई खिलाड़ी नहीं';

  @override
  String playerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count खिलाड़ी',
      one: '$count खिलाड़ी',
    );
    return '$_temp0';
  }

  @override
  String get addYourFirstPlayer => 'अपना पहला खिलाड़ी जोड़ें';

  @override
  String get addPlayer => 'खिलाड़ी जोड़ें';

  @override
  String get couldNotLoadVenuesRetry =>
      'वेन्यू लोड नहीं हो सके। फिर से कोशिश करें';

  @override
  String noVenuesMatch(String query) {
    return '\"$query\" से मेल खाता कोई वेन्यू नहीं है।';
  }

  @override
  String get teamsStillLoading =>
      'आपकी टीमें अभी लोड हो रही हैं — थोड़ी देर में फिर से कोशिश करें।';

  @override
  String get findAnOpponent => 'मैच पोस्ट करें';

  @override
  String get couldNotLoadOpponentRequests =>
      'प्रतिद्वंद्वी रिक्वेस्ट लोड नहीं हो सकीं।';

  @override
  String get couldNotLoadYourTeams => 'आपकी टीमें लोड नहीं हो सकीं।';

  @override
  String get closed => 'बंद';

  @override
  String deleteTeamConfirmation(String teamName) {
    return 'इससे \"$teamName\" और उसके खिलाड़ी हट जाएंगे। इसे वापस नहीं लिया जा सकता।';
  }

  @override
  String get thisPlayer => 'इस खिलाड़ी';

  @override
  String removePlayerConfirmation(String playerName, String teamName) {
    return 'इससे \"$playerName\" को \"$teamName\" से हटा दिया जाएगा। इसे वापस नहीं लिया जा सकता।';
  }

  @override
  String get createTeamAndAddPlayersHint =>
      'टीम बनाएँ और खिलाड़ी जोड़ें — मैच रिक्वेस्ट भेजते समय आप इसे चुनेंगे।';

  @override
  String get teamName => 'टीम का नाम';

  @override
  String get editPlayer => 'खिलाड़ी एडिट करें';

  @override
  String get playerNameHint => 'खिलाड़ी का नाम';

  @override
  String get playerEmailHint => 'खिलाड़ी का ईमेल';

  @override
  String positionInTeam(String teamName) {
    return '$teamName में पोज़िशन';
  }

  @override
  String get saveChangesTitle => 'बदलाव सेव करें';

  @override
  String get selectAnExistingBooking => 'कोई मौजूदा बुकिंग चुनें';

  @override
  String get existingBookingSheetSubtitle =>
      'कोर्ट, तारीख, समय और फ़ीस आपकी चुनी हुई बुकिंग से ली जाती है।';

  @override
  String get existingBookingSearchHint => 'वेन्यू, कोर्ट या बुकिंग रेफ़रेंस';

  @override
  String get couldNotLoadYourBookingsRetry =>
      'आपकी बुकिंग लोड नहीं हो सकीं। फिर से कोशिश करें';

  @override
  String get noBookingMatchesYourSearch =>
      'आपकी खोज से कोई बुकिंग मेल नहीं खाती।';

  @override
  String get noUpcomingBookingsToAttach =>
      'जोड़ने के लिए आपकी कोई आने वाली बुकिंग नहीं है।\nपहले कोर्ट बुक करें, या वेन्यू खुद डालें।';

  @override
  String get courtFee => 'कोर्ट फ़ीस';

  @override
  String get mySidePays => 'मेरी टीम देगी';

  @override
  String get winner => 'विजेता';

  @override
  String get opponent => 'प्रतिद्वंद्वी';

  @override
  String get perPlayer => 'प्रति खिलाड़ी';

  @override
  String perPlayerCount(int count) {
    return 'प्रति खिलाड़ी ($count)';
  }

  @override
  String get youPayIfLoser => 'आप देंगे (हारने पर)';

  @override
  String get youPay => 'आप देंगे';

  @override
  String get matchChatNotOpenYet => 'मैच चैट अभी नहीं खुली है।';

  @override
  String get matchDetails => 'मैच की जानकारी';

  @override
  String get matchNoLongerAvailable => 'यह मैच अब उपलब्ध नहीं है।';

  @override
  String get kickoff => 'किकऑफ़';

  @override
  String get slot => 'स्लॉट';

  @override
  String get format => 'फ़ॉर्मैट';

  @override
  String get linkedVenueBooking => 'जुड़ी हुई वेन्यू बुकिंग';

  @override
  String get notSet => 'तय नहीं';

  @override
  String get venueLinkedToThisMatch => 'इस मैच से जुड़ा वेन्यू';

  @override
  String get arrangedOutsideTheApp => 'ऐप के बाहर तय किया गया';

  @override
  String get bookingReference => 'बुकिंग रेफ़रेंस';

  @override
  String get costSplit => 'खर्च';

  @override
  String get totalCourtFee => 'कुल कोर्ट फ़ीस';

  @override
  String get matchChat => 'मैच चैट';

  @override
  String get openMatchChat => 'मैच चैट खोलें';

  @override
  String get yourShare => 'आपका हिस्सा';

  @override
  String get opponentShare => 'प्रतिद्वंद्वी का हिस्सा';

  @override
  String get decidedByResult => 'नतीजे से तय होगा';

  @override
  String get versusAbbr => 'VS';

  @override
  String get matchCreatedChatRoomOpened => 'मैच बन गया · चैट रूम खुल गया';

  @override
  String get waitingOnFinalConfirmation => 'अंतिम पुष्टि का इंतज़ार';

  @override
  String get team => 'टीम';

  @override
  String get chatRoomCreatedAutomatically => 'चैट रूम अपने-आप बन गया';

  @override
  String get chatOpensOnceOpponentConfirmed =>
      'प्रतिद्वंद्वी की पुष्टि होते ही चैट खुलेगी';

  @override
  String get matchChatEnabledDescription =>
      'दूसरे कप्तान के साथ किट, पहुँचने का समय और कोर्ट फ़ीस तय करें।';

  @override
  String get matchChatPendingDescription =>
      'मैच बनते ही दोनों कप्तानों को एक्सेस मिल जाता है।';

  @override
  String percentInParentheses(int percent) {
    return '($percent%)';
  }

  @override
  String playTeamQuestion(String teamName) {
    return '$teamName से खेलें?';
  }

  @override
  String selectOpponentConfirmSolo(String teamName) {
    return 'मैच पक्का हो जाएगा और $teamName के साथ चैट खुल जाएगी।';
  }

  @override
  String selectOpponentConfirmWithOthers(String teamName, int others) {
    String _temp0 = intl.Intl.pluralLogic(
      others,
      locale: localeName,
      other: 'बाकी $others टीमों',
      one: 'बाकी $others टीम',
    );
    return '$teamName के साथ मैच पक्का हो जाएगा। $_temp0 को मना कर दिया जाएगा।';
  }

  @override
  String get confirmOpponent => 'हाँ, इनसे खेलें';

  @override
  String matchConfirmedWithTeam(String teamName) {
    return '$teamName के साथ मैच कन्फर्म हो गया।';
  }

  @override
  String matchConfirmedWithTeamOthersRejected(String teamName, int others) {
    String _temp0 = intl.Intl.pluralLogic(
      others,
      locale: localeName,
      other: '$others निमंत्रण',
      one: '$others निमंत्रण',
    );
    return '$teamName के साथ मैच कन्फर्म हो गया। $_temp0 अपने-आप अस्वीकार हो गए।';
  }

  @override
  String get waitingForInvitationsMessage =>
      'आपकी रिक्वेस्ट सभी योग्य टीमों को दिख रही है। जैसे ही कोई टीम स्वीकार करेगी, उसका इनविटेशन यहाँ दिखेगा।';

  @override
  String get selectOneOpponentMessage =>
      'जानकारी तय करने के लिए कप्तान को मैसेज करें, फिर जिस टीम पर भरोसा हो उसे कन्फ़र्म करें। आप पहले और स्वीकृतियों का इंतज़ार कर सकते हैं — एक को कन्फ़र्म करते ही बाकी इनविटेशन अपने-आप अस्वीकृत हो जाते हैं।';

  @override
  String invitationsReceived(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count निमंत्रण मिले',
      one: '$count निमंत्रण मिले',
    );
    return '$_temp0';
  }

  @override
  String totalLoserPaysMore(String total) {
    return 'कुल $total · हारने वाला ज़्यादा देगा';
  }

  @override
  String totalWithYourShare(String total, String share, int percent) {
    return 'कुल $total · आपका हिस्सा $share ($percent%)';
  }

  @override
  String theirShare(String share) {
    return 'उनका हिस्सा $share';
  }

  @override
  String get loserPaysDecidedByResult => 'हारने वाला देगा — नतीजे से तय होगा';

  @override
  String ifTheyLose(String amount) {
    return 'अगर वे हारें तो $amount';
  }

  @override
  String playersCount(int count) {
    return '$count खिलाड़ी';
  }

  @override
  String answeredAt(String when) {
    return '$when जवाब दिया';
  }

  @override
  String acceptedAt(String when) {
    return '$when स्वीकार किया';
  }

  @override
  String chatWith(String name) {
    return '$name से चैट करें';
  }

  @override
  String get thisTeam => 'इस टीम';

  @override
  String matchConfirmedWith(String opponent) {
    return '$opponent के साथ मैच कन्फर्म हुआ';
  }

  @override
  String confirmingRejectsOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count निमंत्रण',
      one: '$count निमंत्रण',
    );
    return 'कन्फर्म करने पर बाकी $_temp0 अपने-आप अस्वीकार हो जाएंगे।';
  }

  @override
  String get invitations => 'पूछे गए';

  @override
  String get requestNoLongerAvailable => 'यह रिक्वेस्ट अब उपलब्ध नहीं है।';

  @override
  String get waitingForInvitations => 'इनविटेशन का इंतज़ार';

  @override
  String get selectOneOpponent => 'एक प्रतिद्वंद्वी चुनें';

  @override
  String get noInvitationsYet => 'अभी यहाँ कुछ नहीं';

  @override
  String get loadingInvitations => 'टीमें लोड हो रही हैं…';

  @override
  String get checkingForNewInvitations => 'नई टीमें देख रहे हैं…';

  @override
  String get waitingForTeamsToAccept => 'टीमों का इंतज़ार';

  @override
  String get pullDownToRefreshInvitations =>
      'कोई टीम खेलना चाहेगी तो हम बताएँगे। रिफ़्रेश के लिए नीचे खींचें।';

  @override
  String get viewMatchDetails => 'मैच की जानकारी देखें';

  @override
  String get selectThisOpponent => 'यह प्रतिद्वंद्वी चुनें';

  @override
  String teamCreatedSendAcceptance(String teamName) {
    return '$teamName बन गई — अब आप अपनी स्वीकृति भेज सकते हैं।';
  }

  @override
  String get acceptChallengeGuidance =>
      'खेलने वाली टीम चुनें और अपनी स्वीकृति भेजें — आप पहले टीम सेक्शन से रिक्वेस्ट करने वाले को मैसेज कर सकते हैं। उन्हें कई स्वीकृतियाँ मिल सकती हैं और वे एक प्रतिद्वंद्वी चुनेंगे। कोर्ट फ़ीस वेन्यू पर ही चुकाई जाती है।';

  @override
  String get confirmSquadSizeBeforeCommit =>
      'टीम पक्की करने से पहले खिलाड़ियों की संख्या और समय कन्फ़र्म करें।';

  @override
  String get needTeamToAcceptChallenge =>
      'यह चैलेंज स्वीकार करने के लिए आपको एक टीम चाहिए। अभी नाम रखें और खिलाड़ी बाद में जोड़ें।';

  @override
  String amountCourtFee(String amount) {
    return '$amount कोर्ट शुल्क';
  }

  @override
  String feeTheLoserPays(String fee) {
    return '$fee · हारने वाला देगा';
  }

  @override
  String feeLoseAndYouPay(String fee, String amount) {
    return '$fee · हारे तो आप $amount देंगे';
  }

  @override
  String feeLoserPaysAmount(String fee, String amount) {
    return '$fee · हारने वाला $amount देगा';
  }

  @override
  String feeYourShare(String fee, String share, int percent) {
    return '$fee · आपका हिस्सा $share ($percent%)';
  }

  @override
  String amountPerPlayer(String amount) {
    return '$amount / खिलाड़ी';
  }

  @override
  String get winAndPayNothingSettledAtVenue =>
      'जीतने पर आपको कुछ नहीं देना। हिसाब मैच के दिन वेन्यू पर होगा।';

  @override
  String rosterTooSmallForFormat(int formatSize) {
    return 'इस टीम में $formatSize से कम खिलाड़ी हैं।';
  }

  @override
  String get acceptanceReachesRequester =>
      'आपकी स्वीकृति रिक्वेस्ट करने वाले तक इनविटेशन के रूप में पहुँचती है।';

  @override
  String get theVenue => 'वेन्यू';

  @override
  String ifTeamPickedMatchCreatedAt(String venue) {
    return 'अगर आपकी टीम चुनी जाती है, तो $venue पर मैच बनाया जाएगा और दोनों टीमों के लिए चैट रूम खुलेगा।';
  }

  @override
  String get somethingWentWrongTryAgain =>
      'कुछ गलत हो गया। कृपया फिर से कोशिश करें।';

  @override
  String get requesterCannotBeMessagedYet =>
      'रिक्वेस्ट करने वाले को अभी मैसेज नहीं किया जा सकता।';

  @override
  String get acceptRequest => 'यह मैच खेलें';

  @override
  String get acceptanceSentRequesterWillConfirm =>
      'भेज दिया! आपकी टीम चुनी गई तो हम बताएँगे।';

  @override
  String get acceptChallengeNoPaymentNeeded =>
      'यह चैलेंज स्वीकार करें — पेमेंट की ज़रूरत नहीं';

  @override
  String get messageToTheRequester => 'मैसेज (वैकल्पिक)';

  @override
  String get anythingOtherCaptainShouldKnow =>
      'दूसरे कप्तान को कुछ बताना हो तो…';

  @override
  String get sendAcceptance => 'खेलने के लिए पूछें';

  @override
  String get requestHasNoContactToMessage =>
      'इस रिक्वेस्ट में मैसेज करने के लिए कोई संपर्क नहीं था।';

  @override
  String get teamNameExampleHint => 'जैसे Thamel Tigers';

  @override
  String get ifYouLose => 'अगर आप हारें';

  @override
  String get settledWithVenueOnMatchDay => 'हिसाब मैच के दिन वेन्यू पर होगा।';

  @override
  String get whatHappensNext => 'आगे क्या होगा';

  @override
  String get mayWaitForOtherTeamsThenSelect =>
      'वे दूसरी टीमों का इंतज़ार करके एक प्रतिद्वंद्वी चुन सकते हैं।';

  @override
  String get reviewInvitation => 'इनविटेशन देखें';

  @override
  String reviewInvitations(int count) {
    return '$count निमंत्रण देखें';
  }

  @override
  String get matchDetailsLower => 'मैच की जानकारी';

  @override
  String get theCostSplit => 'खर्च का बँटवारा';

  @override
  String draftNotPublishedFinishStep(String step) {
    return 'अभी पोस्ट नहीं हुआ। अगला: $step।';
  }

  @override
  String removeRequestConfirmation(String teamName) {
    return '$teamName का पोस्ट किया मैच हट जाएगा। इसे वापस नहीं लाया जा सकता।';
  }

  @override
  String courtFeeSplitNotSetYet(String total) {
    return '$total कोर्ट शुल्क · बंटवारा अभी तय नहीं';
  }

  @override
  String loserPaysTotal(String total) {
    return 'हारने वाला देगा · कुल $total';
  }

  @override
  String get decidedByMatchResult => 'मैच के नतीजे से तय होगा';

  @override
  String loserPaysAmount(String amount) {
    return 'हारने वाला $amount देगा';
  }

  @override
  String amountTotal(String total) {
    return 'कुल $total';
  }

  @override
  String ifLoserTotal(String share, String total) {
    return 'हारने पर $share · कुल $total';
  }

  @override
  String sharePercentOfTotal(String share, int percent, String total) {
    return '$share · $total का $percent%';
  }

  @override
  String opponentNamed(String teamName) {
    return 'विरोधी टीम: $teamName';
  }

  @override
  String teamsWantToPlayPickOne(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count टीमें खेलना चाहती हैं। एक चुनें',
      one: '$count टीम खेलना चाहती है। देखें',
    );
    return '$_temp0';
  }

  @override
  String get submittedWaitingForApproval =>
      'जाँच हो रही है। मंज़ूरी के बाद टीमों को दिखेगा।';

  @override
  String get acceptanceSentWaitingForPick =>
      'आपने खेलने के लिए पूछा है। उनके टीम चुनने का इंतज़ार है।';

  @override
  String get noInvitationsYetMessage =>
      'जिन मैचों के लिए आप पूछते हैं, वे दूसरी टीम के चुनने तक यहाँ रहते हैं।';

  @override
  String get needOpponent => 'खुले';

  @override
  String get myRequests => 'मेरी पोस्ट';

  @override
  String get couldNotLoadTheseRequests => 'ये रिक्वेस्ट लोड नहीं हो सकीं।';

  @override
  String get awaitingInvitations => 'टीमों का इंतज़ार';

  @override
  String get kickOffTimeNotSetYet => 'किकऑफ़ का समय अभी तय नहीं है';

  @override
  String get venueNotChosenYet => 'वेन्यू अभी चुना नहीं गया';

  @override
  String get viewMatchDetailsTitle => 'मैच की जानकारी देखें';

  @override
  String get acceptRequestTitle => 'यह मैच खेलें';

  @override
  String get nothingToActOn => 'अभी कोई खुला मैच नहीं';

  @override
  String get openRequestsWillAppearHere =>
      'अपना मैच पोस्ट करें, दूसरी टीमें आपसे जुड़ेंगी।';

  @override
  String get noRequestsSent => 'आपने कोई मैच पोस्ट नहीं किया';

  @override
  String get noRequestsSentMessage =>
      'मैच पोस्ट करें, टीमें आपसे खेलने के लिए पूछेंगी।';

  @override
  String get noSettledRequests => 'अभी कोई पक्का मैच नहीं';

  @override
  String get noSettledRequestsMessage =>
      'दोनों टीमों के मानने पर मैच यहाँ दिखेगा।';

  @override
  String get fillInExternalVenueDetails =>
      'वेन्यू, उसकी लोकेशन, फ़ीस और बुक की गई तारीख व समय भरें।';

  @override
  String rsAmount(String amount) {
    return 'Rs $amount';
  }

  @override
  String maxPlayersLabel(Object count) {
    return '$count खिलाड़ी';
  }

  @override
  String get whoPlaysGuidance =>
      'खेलने वाली टीम चुनें — उसके खिलाड़ियों की संख्या से बाद में दिखने वाला प्रति खिलाड़ी हिस्सा तय होता है — फिर बताएँ कि आपको कैसा मैच चाहिए। मैच की तारीख और समय अगले स्टेप में जोड़ी जाने वाली बुकिंग से आते हैं।';

  @override
  String get noTeamsYetCreateRequestMessage =>
      'रिक्वेस्ट टीम के नाम से पब्लिश होती है, इसलिए यह मैच खेलने वाली टीम बनाएँ।';

  @override
  String get venueAlreadyBookedMessage =>
      'पब्लिश की गई रिक्वेस्ट में हमेशा वेन्यू होता है, ताकि प्रतिद्वंद्वियों को ठीक-ठीक पता हो कि वे कहाँ और कब खेल रहे हैं।';

  @override
  String get venueBookingConfirmed => 'वेन्यू बुकिंग कन्फ़र्म हो गई';

  @override
  String get configureCostSplitMessage =>
      'तय करें कि कोर्ट फ़ीस प्रतिद्वंद्वी के साथ कैसे बाँटी जाए। स्वीकार करने वाली टीम पेमेंट से पहले यही नियम देखती है।';

  @override
  String get reviewAndPublishMessage =>
      'टीमें खेलने के लिए पूछेंगी। आप अपनी पसंद की टीम चुनेंगे।';

  @override
  String loserPaysPercent(int percent) {
    return 'हारने वाला $percent% देगा';
  }

  @override
  String youPayPercent(int percent) {
    return 'आप $percent% देंगे';
  }

  @override
  String get afterPublishingNote =>
      'पब्लिश करने के बाद रिक्वेस्ट सभी योग्य टीमों को दिखने लगती है और उनके इनविटेशन मेरी रिक्वेस्ट में आते हैं।';

  @override
  String bookingReferenceLine(String reference) {
    return 'बुकिंग $reference';
  }

  @override
  String get teamAndMatch => 'टीम';

  @override
  String get publish => 'पोस्ट';

  @override
  String get teamAndMatchSubtitle => 'कौन खेलेगा';

  @override
  String get attachTheCourtBooking => 'कहाँ और कब';

  @override
  String get whoPaysWhat => 'कौन क्या देगा';

  @override
  String get reviewAndGoLive => 'जाँचें और पोस्ट करें';

  @override
  String get someMatchDetailsStillLoading =>
      'मैच की कुछ जानकारी अभी लोड हो रही है। कृपया फिर से कोशिश करें।';

  @override
  String get selectTheTeamThatWillPlay => 'खेलने वाली टीम चुनें।';

  @override
  String get pickAMatchTypeToContinue =>
      'जारी रखने के लिए मैच का प्रकार चुनें।';

  @override
  String get pickVenueThenConfirmSlot =>
      'वेन्यू चुनें, फिर कोर्ट स्लॉट कन्फ़र्म करें।';

  @override
  String get selectBookingThatHostsMatch =>
      'वह बुकिंग चुनें जिसमें यह मैच होगा।';

  @override
  String get endTimeMustBeAfterStartTime =>
      'खत्म होने का समय शुरू होने के समय के बाद होना चाहिए।';

  @override
  String get completeThisStepToContinue =>
      'जारी रखने के लिए यह स्टेप पूरा करें।';

  @override
  String get selectBookableVenueFirst => 'पहले बुक करने लायक वेन्यू चुनें।';

  @override
  String get kickoffAndVenue => 'किकऑफ़ और वेन्यू';

  @override
  String get futsalVenue => 'फ़ुटसल वेन्यू';

  @override
  String get publishRequest => 'मैच पोस्ट करें';

  @override
  String get continueLabel => 'जारी रखें';

  @override
  String get whoPlaysAndWhatMatch => 'कौन खेलेगा, और कैसा मैच?';

  @override
  String get selectOrCreateTeam => 'टीम चुनें / बनाएँ';

  @override
  String get couldNotLoadYourTeamsTitle => 'आपकी टीमें लोड नहीं हो सकीं';

  @override
  String get couldNotLoadMatchTypes => 'मैच के प्रकार लोड नहीं हो सके।';

  @override
  String get opponentLevel => 'विरोधी टीम का लेवल';

  @override
  String get matchPreview => 'मैच प्रीव्यू';

  @override
  String get noTeamSelectedYet => 'अभी तक कोई टीम नहीं चुनी गई';

  @override
  String get dateTimeVenueSetOnNextStep =>
      'तारीख, समय और वेन्यू अगले स्टेप में तय होंगे';

  @override
  String get venueAlreadyBooked => 'वेन्यू पहले से बुक है?';

  @override
  String get venueArrangement => 'वेन्यू की व्यवस्था';

  @override
  String get yesAlreadyBookedVenue =>
      'हाँ — मैंने वेन्यू पहले ही बुक कर लिया है';

  @override
  String get yesAlreadyBookedVenueSubtitle =>
      'अपनी कोई बुकिंग जोड़ें, या बाहर की बुकिंग डालें।';

  @override
  String get noFindAndBookCourtNow => 'नहीं — अभी कोर्ट ढूँढकर बुक करें';

  @override
  String get noFindAndBookCourtNowSubtitle =>
      'वेन्यू देखें, कोर्ट, तारीख और समय चुनें, फिर कन्फ़र्म करें।';

  @override
  String get selectExistingBooking => 'मौजूदा बुकिंग चुनें';

  @override
  String get myBookingsLower => 'मेरी बुकिंग';

  @override
  String get bookedElsewhere => 'मैंने कहीं और बुक किया है';

  @override
  String get chooseFromYourBookings => 'अपनी बुकिंग में से चुनें';

  @override
  String get bookingDetailsFilledInForYou =>
      'तारीख, समय और फ़ीस अपने-आप भर जाएगी';

  @override
  String get bookingAttached => 'बुकिंग जुड़ गई';

  @override
  String get venueName => 'वेन्यू का नाम';

  @override
  String get enterTheBookedVenue => 'बुक किया गया वेन्यू डालें';

  @override
  String get enterTheVenueName => 'वेन्यू का नाम डालें';

  @override
  String get venueLocation => 'वेन्यू की लोकेशन';

  @override
  String get areaCityOrFullAddress => 'इलाका, शहर या पूरा पता';

  @override
  String get enterTheVenueLocation => 'वेन्यू की लोकेशन डालें';

  @override
  String get whatYouPaidForTheCourt => 'कोर्ट के लिए आपने कितना चुकाया';

  @override
  String get enterTheTotalCourtFee => 'कोर्ट की कुल फ़ीस डालें';

  @override
  String get bookedDateAndTime => 'बुक की गई तारीख और समय';

  @override
  String get findAndBookACourtNow => 'कोर्ट और समय चुनें';

  @override
  String get chooseCourtDateAndSlot => 'खाली समय देखें और बुक करें';

  @override
  String get open => 'खुला';

  @override
  String get configureTheCostSplitRule => 'खर्च बाँटने का नियम सेट करें';

  @override
  String get reviewAndPublish => 'जाँचें और पोस्ट करें';

  @override
  String get addAMessageOptional => 'मैसेज (वैकल्पिक)';

  @override
  String get requestSummary => 'रिक्वेस्ट का सारांश';

  @override
  String get match => 'मैच';

  @override
  String teamCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count टीमें',
      one: '$count टीम',
    );
    return '$_temp0';
  }

  @override
  String requestCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अनुरोध',
      one: '$count अनुरोध',
    );
    return '$_temp0';
  }

  @override
  String openCount(int count) {
    return '$count खुले';
  }

  @override
  String get chatUnavailable => 'चैट उपलब्ध नहीं है';

  @override
  String get couldNotLoadCourtWeek =>
      'सर्वर से इस कोर्ट का हफ़्ता लोड नहीं हो सका।';

  @override
  String get couldNotLoadDaySlots => 'सर्वर से दिन के स्लॉट लोड नहीं हो सके।';

  @override
  String get slotCouldNotBeHeld =>
      'यह स्लॉट होल्ड नहीं हो सका। हो सकता है यह अभी-अभी बुक हुआ हो।';

  @override
  String get partlyPaid => 'आंशिक भुगतान';

  @override
  String venueNumber(Object id) {
    return 'वेन्यू $id';
  }

  @override
  String courtNumber(Object id) {
    return 'कोर्ट $id';
  }

  @override
  String get upcoming => 'आने वाली';

  @override
  String get inProgress => 'चल रही है';

  @override
  String get outstandingPayment => 'बकाया भुगतान';

  @override
  String get onHold => 'होल्ड पर';

  @override
  String get noSlots => 'कोई स्लॉट नहीं';

  @override
  String get courtInactive => 'कोर्ट निष्क्रिय';

  @override
  String get closedAllDay => 'पूरे दिन बंद';

  @override
  String get noScheduleSet => 'कोई शेड्यूल सेट नहीं';

  @override
  String get weekSunToSat => 'रवि – शनि';

  @override
  String get fromToday => 'आज से';

  @override
  String noSlotsOn(String day) {
    return '$day को कोई स्लॉट नहीं';
  }

  @override
  String closedOn(String day) {
    return '$day को बंद';
  }

  @override
  String get past => 'पिछली';

  @override
  String get unpaid => 'भुगतान नहीं हुआ';

  @override
  String get liveSlotsDidNotLoad =>
      'लाइव स्लॉट लोड नहीं हुए — कोर्ट का शेड्यूल दिखा रहे हैं।';

  @override
  String get bookingLower => 'बुकिंग';

  @override
  String get bookingsLower => 'बुकिंग';

  @override
  String get valueLower => 'वैल्यू';

  @override
  String get dueLower => 'बकाया';

  @override
  String get paidLower => 'चुकाया';

  @override
  String get tapToShowOnBoard => '. बोर्ड पर दिखाने के लिए टैप करें';

  @override
  String hoursShort(Object hours) {
    return '$hours घं';
  }

  @override
  String openCourtHoursBooked(Object booked, Object sellable) {
    return '$sellable खुले कोर्ट-घंटों में से $booked बुक हुए';
  }

  @override
  String hoursPassedUnbooked(Object hours) {
    return ' · $hours घं बिना बुकिंग के बीत गए';
  }

  @override
  String occupancySemantics(int percent, Object booked, Object sellable) {
    return 'खुले कोर्ट समय का $percent प्रतिशत बुक हुआ। $sellable घंटों में से $booked।';
  }

  @override
  String get closeBookingDetails => 'बुकिंग डिटेल बंद करें';

  @override
  String get customer => 'ग्राहक';

  @override
  String get slots => 'स्लॉट';

  @override
  String get paymentsHeader => 'पेमेंट';

  @override
  String get actionsAndReceipt => 'एक्शन और रसीद';

  @override
  String get actionsAndReceiptNotInDemo => 'एक्शन और रसीद (डेमो में नहीं)';

  @override
  String get noCourtsMatchFilters =>
      'इन फ़िल्टर से मेल खाता कोई कोर्ट नहीं है।';

  @override
  String get dateSlotsCouldNotLoad => 'इस तारीख के स्लॉट लोड नहीं हो सके।';

  @override
  String get full => 'फ़ुल';

  @override
  String get weekLink => 'हफ़्ता ›';

  @override
  String get nextFree => 'अगला खाली';

  @override
  String get noneLeft => 'कोई नहीं बचा';

  @override
  String get hideEarlier => 'पहले वाले छिपाएँ';

  @override
  String get noSlotsLeftOnDay => 'इस दिन कोई स्लॉट नहीं बचा।';

  @override
  String get onCourtNow => 'अभी कोर्ट पर';

  @override
  String get nextBooking => 'अगली बुकिंग';

  @override
  String get none => 'कोई नहीं';

  @override
  String get priceOnConfirmationLower => 'कन्फ़र्मेशन पर कीमत';

  @override
  String get loadingCourtsSlots => 'कोर्ट के स्लॉट लोड हो रहे हैं';

  @override
  String courtsFreeSummary(int count, Object free) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count कोर्ट · $free खाली',
      one: '$count कोर्ट · $free खाली',
    );
    return '$_temp0';
  }

  @override
  String get availableThisWeek => 'इस सप्ताह उपलब्ध';

  @override
  String slotsDuration(Object duration) {
    return '$duration के स्लॉट';
  }

  @override
  String showEarlier(int count) {
    return 'पहले के दिखाएँ ($count)';
  }

  @override
  String bookingTill(Object name, Object time) {
    return '$name · $time तक';
  }

  @override
  String availableSlotSemantics(String time, String selected, String price) {
    String _temp0 = intl.Intl.selectLogic(selected, {
      'true': '$time, चुना गया, $price। हटाने के लिए टैप करें।',
      'other': '$time, उपलब्ध, $price। बुकिंग में जोड़ने के लिए टैप करें।',
    });
    return '$_temp0';
  }

  @override
  String bookedSlotSemantics(
    String time,
    String phase,
    String customer,
    String payment,
  ) {
    return '$time, $phase, $customer, $payment। विवरण के लिए टैप करें।';
  }

  @override
  String closedSlotSemantics(String time) {
    return '$time, बंद';
  }

  @override
  String pastSlotSemantics(String time) {
    return '$time, बीत चुका';
  }

  @override
  String get there => 'दोस्त';

  @override
  String get previousDay => 'पिछला दिन';

  @override
  String get nextDay => 'अगला दिन';

  @override
  String get mondayUpper => 'सोमवार';

  @override
  String get tuesdayUpper => 'मंगलवार';

  @override
  String get wednesdayUpper => 'बुधवार';

  @override
  String get thursdayUpper => 'गुरुवार';

  @override
  String get fridayUpper => 'शुक्रवार';

  @override
  String get saturdayUpper => 'शनिवार';

  @override
  String get sundayUpper => 'रविवार';

  @override
  String get showingToday => 'आज दिखा रहे हैं';

  @override
  String get goToToday => 'आज पर जाएँ';

  @override
  String get showNormalHome => 'सामान्य होम दिखाएँ';

  @override
  String get showOperationsHome => 'ऑपरेशन होम दिखाएँ';

  @override
  String get operationsHomeSelected => 'ऑपरेशन होम चुना गया';

  @override
  String get normalHomeSelected => 'सामान्य होम चुना गया';

  @override
  String get ops => 'ऑप्स';

  @override
  String get oneVenue => '1 वेन्यू';

  @override
  String get allCourts => 'सभी कोर्ट';

  @override
  String get oneCourt => '1 कोर्ट';

  @override
  String get bookingStatus => 'बुकिंग स्टेटस';

  @override
  String get anyStatus => 'कोई भी स्टेटस';

  @override
  String get namePhoneOrReference => 'नाम, फ़ोन या रेफ़रेंस';

  @override
  String get resetFilters => 'फ़िल्टर रीसेट करें';

  @override
  String get noMatches => 'कोई मैच नहीं';

  @override
  String get showAll => 'सभी दिखाएँ';

  @override
  String greetingWithName(String greeting, String name) {
    return '$greeting, $name 👋';
  }

  @override
  String selectedDateChange(String date) {
    return 'चुनी गई तारीख $date। तारीख बदलें';
  }

  @override
  String venuesCount(int count) {
    return '$count वेन्यू';
  }

  @override
  String courtsCount(int count) {
    return '$count कोर्ट';
  }

  @override
  String searchIn(String what) {
    return '$what खोजें';
  }

  @override
  String allOf(String what) {
    return 'सभी $what';
  }

  @override
  String applyCount(int count) {
    return 'लागू करें ($count)';
  }

  @override
  String get noCourtsMatchVenueFilter =>
      'वेन्यू फ़िल्टर से मेल खाता कोई कोर्ट नहीं है।';

  @override
  String get fullThisWeek => 'इस हफ़्ते फ़ुल';

  @override
  String get previousWeek => 'पिछला हफ़्ता';

  @override
  String get nextWeek => 'अगला हफ़्ता';

  @override
  String get weekStartsFrom => 'हफ़्ता शुरू होता है';

  @override
  String get weekStartsFromHeader => 'हफ़्ता शुरू होता है';

  @override
  String get sundayInitial => 'र';

  @override
  String get mondayInitial => 'सो';

  @override
  String get tuesdayInitial => 'मं';

  @override
  String get wednesdayInitial => 'बु';

  @override
  String get thursdayInitial => 'गु';

  @override
  String get fridayInitial => 'शु';

  @override
  String get saturdayInitial => 'श';

  @override
  String get calendarWeek => 'कैलेंडर हफ़्ता';

  @override
  String get startingToday => 'आज से शुरू';

  @override
  String get sundayToSaturday => 'रविवार से शनिवार';

  @override
  String get todayAndNextSixDays => 'आज और अगले 6 दिन';

  @override
  String get timeSlot => 'टाइम स्लॉट';

  @override
  String get sameBooking => 'वही बुकिंग';

  @override
  String get customerLower => 'ग्राहक';

  @override
  String get closedLower => 'बंद';

  @override
  String get loadingCourtWeek => 'इस कोर्ट का हफ़्ता लोड हो रहा है';

  @override
  String thisWeekRange(String range) {
    return 'इस हफ़्ते · $range';
  }

  @override
  String courtClosedAllWeek(String court) {
    return '$court पूरे हफ़्ते बंद है।';
  }

  @override
  String courtHasNoSlotsThisWeek(String court) {
    return '$court में इस हफ़्ते के लिए कोई स्लॉट सेट नहीं है।';
  }

  @override
  String timeRangeSemantics(String start, String end) {
    return '$start से $end तक';
  }

  @override
  String weekAvailableSlotSemantics(
    String when,
    String selected,
    String price,
  ) {
    String _temp0 = intl.Intl.selectLogic(selected, {
      'true': '$when, चुना गया, $price',
      'other': '$when, उपलब्ध, $price',
    });
    return '$_temp0';
  }

  @override
  String weekBookedSlotSemantics(
    String when,
    String phase,
    String customer,
    String payment,
  ) {
    return '$when, $phase, $customer, $payment';
  }

  @override
  String slotNoteSemantics(String when, String note) {
    return '$when, $note';
  }

  @override
  String noSlotSemantics(String when) {
    return '$when, कोई स्लॉट नहीं';
  }

  @override
  String get couldNotLoadYourVenues => 'आपके वेन्यू लोड नहीं हो सके';

  @override
  String get checkConnectionAndRetry =>
      'अपना कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String get noVenuesToManageYet => 'मैनेज करने के लिए अभी कोई वेन्यू नहीं है';

  @override
  String get noVenuesToManageMessage =>
      'कोर्ट वाला वेन्यू अप्रूव होने के बाद आज की बुकिंग और उपलब्धता यहाँ दिखेगी।';

  @override
  String get refresh => 'रिफ़्रेश करें';

  @override
  String get bookingsForDateCouldNotLoad =>
      'इस तारीख की बुकिंग लोड नहीं हो सकीं।';

  @override
  String get priceOnConfirmation => 'कन्फ़र्मेशन पर कीमत';

  @override
  String get clearSelection => 'चयन हटाएँ';

  @override
  String get review => 'रिव्यू';

  @override
  String get loadingTodaysOperations => 'आज के ऑपरेशन लोड हो रहे हैं';

  @override
  String get availability => 'उपलब्धता';

  @override
  String get statusKey => 'स्टेटस की';

  @override
  String get hideStatuses => 'स्टेटस छिपाएँ';

  @override
  String get viewStatuses => 'स्टेटस देखें';

  @override
  String get day => 'दिन';

  @override
  String get week => 'हफ़्ता';

  @override
  String get everyCourtToday => 'आज सभी कोर्ट';

  @override
  String get oneCourtWholeWeek => 'एक कोर्ट, पूरा हफ़्ता';

  @override
  String todayWithDate(String date) {
    return 'आज · $date';
  }

  @override
  String selectionHeadline(int slots, String hours) {
    String _temp0 = intl.Intl.pluralLogic(
      slots,
      locale: localeName,
      other: '$slots स्लॉट',
      one: '$slots स्लॉट',
    );
    return '$_temp0 · $hours कोर्ट-घंटे';
  }

  @override
  String estimatedPrice(String amount, String allPriced) {
    String _temp0 = intl.Intl.selectLogic(allPriced, {
      'true': 'अनुमानित $amount',
      'other': 'अनुमानित $amount से',
    });
    return '$_temp0';
  }

  @override
  String courtsPriceDetail(int courts, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      courts,
      locale: localeName,
      other: '$courts कोर्ट',
      one: '$courts कोर्ट',
    );
    return '$_temp0 · $price';
  }

  @override
  String selectedSummarySemantics(String headline, String detail) {
    return 'चुना गया: $headline, $detail';
  }

  @override
  String get couldNotReadCandidates => 'सर्वर से कैंडिडेट नहीं पढ़े जा सके।';

  @override
  String get cash => 'कैश';

  @override
  String get enterAmountForEveryPayment =>
      'हर पेमेंट की राशि डालें, या उसे हटा दें।';

  @override
  String get releaseHeldSlotsTitle => 'होल्ड किए गए स्लॉट छोड़ें?';

  @override
  String get releaseOneHeldSlotMessage =>
      'इस बुकिंग के लिए होल्ड किया गया स्लॉट फिर से बिक्री पर चला जाएगा। आपका चयन बना रहेगा।';

  @override
  String get keepReviewing => 'रिव्यू जारी रखें';

  @override
  String get releaseAndClose => 'छोड़ें और बंद करें';

  @override
  String get removeAll => 'सभी हटाएँ';

  @override
  String get manualBookingSentence => 'मैनुअल बुकिंग';

  @override
  String get customerAndPayment => 'ग्राहक और पेमेंट';

  @override
  String get reviewBooking => 'बुकिंग रिव्यू करें';

  @override
  String get pickFreeSlotsOnBoard => 'बोर्ड पर खाली स्लॉट चुनें';

  @override
  String get closePanel => 'पैनल बंद करें';

  @override
  String get bookForToday => 'आज के लिए बुक करें';

  @override
  String get customerName => 'ग्राहक का नाम';

  @override
  String get enterCustomerName => 'ग्राहक का नाम डालें';

  @override
  String get enterCustomerPhone => 'ग्राहक का फ़ोन नंबर डालें';

  @override
  String get enterValidPhoneNumber => 'सही फ़ोन नंबर डालें';

  @override
  String get advancedPayment => 'अग्रिम पेमेंट';

  @override
  String get amountReceivedNpr => 'मिली राशि (NPR)';

  @override
  String get enterAmountOrRemovePayment => 'राशि डालें, या यह पेमेंट हटाएँ';

  @override
  String get addPaymentRemark => 'पेमेंट रिमार्क जोड़ें';

  @override
  String get subtotalEstimateFrom => 'सबटोटल (अनुमान, से शुरू)';

  @override
  String get subtotalEstimate => 'सबटोटल (अनुमान)';

  @override
  String get received => 'मिला';

  @override
  String get remaining => 'बाकी';

  @override
  String get finalPricesFromServerFootnote =>
      'अगले स्टेप में स्लॉट होल्ड होने पर फ़ाइनल कीमत सर्वर से आती है।';

  @override
  String nothingWasBookedReason(String message) {
    return '$message कुछ भी बुक नहीं हुआ।';
  }

  @override
  String slotConflictNothingBooked(
    String court,
    String start,
    String end,
    String message,
  ) {
    return '$court, $start–$end: $message कुछ भी बुक नहीं हुआ।';
  }

  @override
  String receivedMoreThanPayable(String received, String payable) {
    return 'प्राप्त राशि ($received) देय कुल राशि ($payable) से ज़्यादा है।';
  }

  @override
  String nothingBookedSlotsStillHeld(String reason) {
    return 'कुछ भी बुक नहीं हुआ: $reason स्लॉट अभी भी होल्ड पर हैं — दोबारा कोशिश करने के लिए फिर से पुष्टि करें।';
  }

  @override
  String get nothingBookedSlotsStillHeldNoReason =>
      'कुछ भी बुक नहीं हुआ। स्लॉट अभी भी होल्ड पर हैं — दोबारा कोशिश करने के लिए फिर से पुष्टि करें।';

  @override
  String releaseHeldSlotsMessage(int count) {
    return 'इस बुकिंग के लिए होल्ड किए गए $count स्लॉट फिर से बिक्री के लिए उपलब्ध होंगे। आपका चयन बना रहेगा।';
  }

  @override
  String removeAllSlotsTitle(int count) {
    return 'सभी $count स्लॉट हटाएँ?';
  }

  @override
  String slotsAndCourtsCount(int slots, int courts) {
    String _temp0 = intl.Intl.pluralLogic(
      slots,
      locale: localeName,
      other: '$slots स्लॉट',
      one: '$slots स्लॉट',
    );
    String _temp1 = intl.Intl.pluralLogic(
      courts,
      locale: localeName,
      other: '$courts कोर्ट',
      one: '$courts कोर्ट',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String methodReceivedNpr(String method) {
    return '$method प्राप्त (NPR)';
  }

  @override
  String moreThanTheTotal(String total) {
    return 'कुल राशि ($total) से ज़्यादा';
  }

  @override
  String addPaymentMethod(String method) {
    return '$method जोड़ें';
  }

  @override
  String get existingCandidates => 'मौजूदा कैंडिडेट';

  @override
  String get hideCandidates => 'कैंडिडेट छिपाएँ';

  @override
  String get noMatchingCandidate =>
      'कोई मेल खाता कैंडिडेट नहीं। नया ग्राहक बनाने के लिए इन्हीं डिटेल के साथ आगे बढ़ें।';

  @override
  String get loadMoreCandidates => 'और कैंडिडेट लोड करें';

  @override
  String get unnamedCustomer => 'बिना नाम का ग्राहक';

  @override
  String get reviewedRevisedPrices =>
      'सर्वर ने कुछ स्लॉट की कीमत बोर्ड से अलग रखी है। मैंने बदली हुई कीमतें रिव्यू कर ली हैं।';

  @override
  String get payable => 'देय';

  @override
  String get receivedNow => 'अभी मिला';

  @override
  String get remainingBalance => 'बाकी राशि';

  @override
  String get manualSourceFootnote =>
      'सोर्स: मैनुअल / वेंडर। जहाँ कॉन्फ़िगर हो, वहाँ छूट और फ़ीस सर्वर लागू करता है।';

  @override
  String paymentMethodLine(String methods) {
    return 'भुगतान का तरीका · $methods';
  }

  @override
  String paymentStatusLine(String status) {
    return 'भुगतान स्थिति · $status';
  }

  @override
  String bookingStatusLine(String status) {
    return 'बुकिंग स्थिति · $status';
  }

  @override
  String receivedNowBy(String method) {
    return 'अभी प्राप्त ($method)';
  }

  @override
  String bookedFor(String name) {
    return '$name के लिए बुक किया गया';
  }

  @override
  String bookingsFor(int count, String name) {
    return '$name के लिए $count बुकिंग';
  }

  @override
  String paymentPendingToCollect(String amount) {
    return 'भुगतान लंबित · $amount वसूलना है';
  }

  @override
  String paidInFullBy(String methods) {
    return 'पूरा भुगतान हुआ · $methods';
  }

  @override
  String paidAndToCollect(String paid, String due) {
    return '$paid भुगतान हुआ · $due वसूलना है';
  }

  @override
  String get continueText => 'जारी रखें';

  @override
  String get holdSlotsAndReview => 'स्लॉट होल्ड करें और रिव्यू करें';

  @override
  String get confirmBookingSentence => 'बुकिंग कन्फ़र्म करें';

  @override
  String get newBooking => 'नई बुकिंग';

  @override
  String get clearAllSentence => 'सब हटाएँ';

  @override
  String get tapFreeSlotsOnBoard => 'बोर्ड पर खाली स्लॉट पर टैप करें';

  @override
  String get pickAnyMixOfSlots =>
      'कोई भी कोर्ट, वेन्यू और समय मिलाकर चुनें। अलग समय अलग ही रहते हैं — बीच का गैप कभी बुक नहीं होता।';

  @override
  String get pricedOnHold => 'होल्ड पर कीमत तय';

  @override
  String get holdExpired =>
      'होल्ड की अवधि खत्म — कन्फ़र्म करने पर उपलब्धता फिर से जाँची जाएगी।';

  @override
  String maybeFromPrice(String amount, String isFrom) {
    String _temp0 = intl.Intl.selectLogic(isFrom, {
      'true': '$amount से',
      'other': '$amount',
    });
    return '$_temp0';
  }

  @override
  String selectionFooterSummary(int count, String hours, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count स्लॉट',
      one: '$count स्लॉट',
    );
    return '$_temp0 · $hours कोर्ट-घंटे · $price';
  }

  @override
  String removeSlotAt(String time) {
    return '$time हटाएँ';
  }

  @override
  String ticketRangeLine(
    String date,
    String start,
    String end,
    String duration,
    int count,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count स्लॉट',
      one: '$count स्लॉट',
    );
    return '$date · $start – $end ($duration, $_temp0)';
  }

  @override
  String bookingNumber(String id) {
    return 'बुकिंग #$id';
  }

  @override
  String wasPrice(String amount) {
    return 'पहले $amount';
  }

  @override
  String slotsHeldFor(String minutes, String seconds) {
    return 'स्लॉट होल्ड समय $minutes:$seconds';
  }

  @override
  String slotsCountWithTotal(int count, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count स्लॉट',
      one: '$count स्लॉट',
    );
    return '$_temp0 · $total';
  }

  @override
  String get removeThisPayment => 'यह पेमेंट हटाएँ';

  @override
  String paidBy(String method) {
    return '$method से भुगतान किया';
  }

  @override
  String stepOfThree(String step, String label) {
    return 'चरण $step/3, $label';
  }

  @override
  String get floodlights => 'फ़्लडलाइट';

  @override
  String get parking => 'पार्किंग';

  @override
  String get changingRoom => 'चेंजिंग रूम';

  @override
  String get shower => 'शावर';

  @override
  String get wiFi => 'Wi-Fi';

  @override
  String get firstAid => 'फ़र्स्ट एड';

  @override
  String get liveScoreboard => 'लाइव स्कोरबोर्ड';

  @override
  String get warmUpZone => 'वार्म-अप ज़ोन';

  @override
  String get cafeteria => 'कैफ़ेटेरिया';

  @override
  String get spectatorSeating => 'दर्शकों के बैठने की जगह';

  @override
  String get equipmentRental => 'उपकरण किराए पर';

  @override
  String get lockerStorage => 'लॉकर';

  @override
  String get goalNets => 'गोल नेट';

  @override
  String get scoreboard => 'स्कोरबोर्ड';

  @override
  String get ballStand => 'बॉल स्टैंड';

  @override
  String get benches => 'बेंच';

  @override
  String get drinkingWater => 'पीने का पानी';

  @override
  String get lighting => 'लाइटिंग';

  @override
  String get indoor => 'इनडोर';

  @override
  String get roofed => 'छत वाला';

  @override
  String get changingArea => 'चेंजिंग एरिया';

  @override
  String get washroomAccess => 'वॉशरूम सुविधा';

  @override
  String get parkingAccess => 'पार्किंग सुविधा';

  @override
  String get spectatorZone => 'दर्शक ज़ोन';

  @override
  String get outdoor => 'आउटडोर';

  @override
  String get vendorOnboardingComplete => 'वेंडर ऑनबोर्डिंग पूरी हो गई।';

  @override
  String get draftSaveFailedTryAgain =>
      'ड्राफ़्ट सेव नहीं हुआ। फिर से कोशिश करें।';

  @override
  String get finish => 'पूरा करें';

  @override
  String get selectValidStartAndEndTime =>
      'सही शुरू और खत्म होने का समय चुनें।';

  @override
  String get startAndEndTimeCannotBeSame =>
      'शुरू और खत्म होने का समय एक जैसा नहीं हो सकता।';

  @override
  String get anotherSlot => 'दूसरा स्लॉट';

  @override
  String get timeSlotAlreadyExistsOnSelectedDays =>
      'यह टाइम स्लॉट चुने गए दिन(दिनों) में पहले से मौजूद है।';

  @override
  String timeOverlapsWithOnSelectedDays(String name) {
    return 'चुने गए दिन (दिनों) में यह समय $name से टकराता है।';
  }

  @override
  String get provideFutsalName => 'कृपया अपने वेन्यू का नाम दें।';

  @override
  String get uniqueSlugRequired =>
      'आपके वेन्यू प्रोफ़ाइल के लिए एक यूनिक slug ज़रूरी है।';

  @override
  String get slugInvalidCharacters =>
      'slug में सिर्फ़ छोटे अक्षर (lowercase), नंबर और हाइफ़न हो सकते हैं।';

  @override
  String get enterValidContactPhone => 'कृपया सही संपर्क फ़ोन नंबर डालें।';

  @override
  String get enterValidContactEmail => 'कृपया सही संपर्क ईमेल पता डालें।';

  @override
  String get provideValidWebsiteOrSocialLink =>
      'कृपया सही वेबसाइट या सोशल मीडिया लिंक दें (http/https के साथ)।';

  @override
  String get provideFutsalDescription => 'कृपया अपने वेन्यू का विवरण दें।';

  @override
  String get enterCompleteFutsalAddress =>
      'कृपया अपने वेन्यू का पूरा पता डालें।';

  @override
  String get specifyFutsalExactLocation =>
      'कृपया अपने वेन्यू की सटीक लोकेशन बताएँ।';

  @override
  String get provideLongitudeAndLatitude =>
      'कृपया देशांतर और अक्षांश दोनों दें।';

  @override
  String get selectAtLeastOneFutsalAmenityOrFeature =>
      'कृपया अपने वेन्यू के लिए कम से कम एक सुविधा या फ़ीचर चुनें।';

  @override
  String get specifyCancellationPolicy => 'कृपया अपनी कैंसलेशन पॉलिसी बताएँ।';

  @override
  String get provideFutsalRules => 'कृपया अपने वेन्यू के नियम दें।';

  @override
  String get uploadFutsalCoverImage =>
      'कृपया अपने वेन्यू की कवर इमेज अपलोड करें।';

  @override
  String get uploadAtLeastOneGalleryImage =>
      'कृपया वेन्यू गैलरी में कम से कम एक इमेज अपलोड करें।';

  @override
  String get uploadRequiredCompanyDocuments =>
      'आगे बढ़ने से पहले कृपया ज़रूरी कंपनी दस्तावेज़ अपलोड करें।';

  @override
  String get enterCourtName => 'कोर्ट का नाम डालें।';

  @override
  String get enterCourtBasePrice => 'कोर्ट की बेस कीमत डालें।';

  @override
  String get selectCourtType => 'कोर्ट का प्रकार चुनें।';

  @override
  String get enterCourtDescription => 'कोर्ट का विवरण डालें।';

  @override
  String get uploadAtLeastOneCourtPhoto =>
      'कोर्ट के लिए कम से कम एक फ़ोटो या मेमोरी अपलोड करें।';

  @override
  String get selectAdvancePaymentType => 'एडवांस पेमेंट का प्रकार चुनें।';

  @override
  String get enterAdvancePaymentAmount => 'एडवांस पेमेंट की राशि डालें।';

  @override
  String advanceMustBeAtLeastPercent(String percent) {
    return 'एडवांस कम से कम $percent% होना चाहिए।';
  }

  @override
  String get percentageCannotExceed100 =>
      'प्रतिशत 100 से ज़्यादा नहीं हो सकता।';

  @override
  String get flatAmountCannotExceedBasePrice =>
      'फ़्लैट राशि बेस कीमत से ज़्यादा नहीं हो सकती।';

  @override
  String advanceMustBeAtLeastPercentOfBasePrice(
    String percent,
    String minimum,
  ) {
    return 'एडवांस बेस कीमत का कम से कम $percent% ($minimum) होना चाहिए।';
  }

  @override
  String get uploadAdvancePaymentQr =>
      'एडवांस पेमेंट के लिए इस्तेमाल होने वाला QR अपलोड करें।';

  @override
  String get selectAtLeastOneCourtAmenity =>
      'कोर्ट की कम से कम एक सुविधा चुनें।';

  @override
  String get selectAtLeastOneCourtFacility =>
      'कोर्ट की कम से कम एक फ़ैसिलिटी चुनें।';

  @override
  String get addAtLeastOneSlotForCourt =>
      'इस कोर्ट के लिए कम से कम एक स्लॉट जोड़ें।';

  @override
  String get completeDayAndTimeForAllSlots =>
      'सभी स्लॉट के दिन और समय की डिटेल पूरी करें।';

  @override
  String get resolveOverlappingSlots =>
      'आगे बढ़ने से पहले ओवरलैप हो रहे स्लॉट ठीक करें।';

  @override
  String get thisSlot => 'यह स्लॉट';

  @override
  String saveLabelBeforeContinuing(String label) {
    return 'आगे बढ़ने से पहले $label सेव करें।';
  }

  @override
  String get createFutsalVenueFirst =>
      'पहले अपना वेन्यू बनाएँ — कोर्ट सेव किए गए वेन्यू में जोड़े जाते हैं।';

  @override
  String get finishFutsalStepsBeforeCourts =>
      'कोर्ट सेट अप करने से पहले वेन्यू के सभी स्टेप पूरे करें।';

  @override
  String get next => 'अगला';

  @override
  String get continueToCourts => 'कोर्ट पर आगे बढ़ें';

  @override
  String get reviewAndPublishTitle => 'रिव्यू और पब्लिश';

  @override
  String get addCourtBeforeOpeningCourtSteps =>
      'कोर्ट के स्टेप खोलने से पहले कोर्ट जोड़ें।';

  @override
  String get addCourtBeforeOpeningCourtSubsteps =>
      'कोर्ट के सब-स्टेप खोलने से पहले कोर्ट जोड़ें।';

  @override
  String get addAtLeastOneCourtBeforeContinuing =>
      'आगे बढ़ने से पहले कम से कम एक कोर्ट जोड़ें।';

  @override
  String defaultCourtName(int number) {
    return 'कोर्ट $number';
  }

  @override
  String defaultSlotLabel(int number) {
    return 'स्लॉट $number';
  }

  @override
  String get saveCourtBeforeManagingSlots =>
      'स्लॉट मैनेज करने से पहले कोर्ट सेव करें।';

  @override
  String get saveSlotBeforeSettingPrices =>
      'कीमत सेट करने से पहले स्लॉट सेव करें।';

  @override
  String get waitForCurrentSaveToFinish =>
      'कृपया मौजूदा सेव पूरा होने तक इंतज़ार करें।';

  @override
  String get addAtLeastOneCourtBeforePublishing =>
      'पब्लिश करने से पहले कम से कम एक कोर्ट जोड़ें।';

  @override
  String get addAtLeastOneCourtBeforeFinishing =>
      'पूरा करने से पहले कम से कम एक कोर्ट जोड़ें।';

  @override
  String get aCourt => 'एक कोर्ट';

  @override
  String courtNotSetUpYet(String name) {
    return '$name अभी सेट अप नहीं हुआ है। खत्म करने से पहले इसे पूरा करें।';
  }

  @override
  String get completeAndSaveFutsalBeforeAddingCourts =>
      'कोर्ट जोड़ने से पहले वेन्यू पूरा करके सेव करें।';

  @override
  String get mediaLibrary => 'मीडिया लाइब्रेरी';

  @override
  String get selectSavedMediaOrAddNewFiles =>
      'इस सेक्शन के लिए सेव की गई मीडिया चुनें या नई फ़ाइलें जोड़ें।';

  @override
  String removeFromSavedCollectionPrompt(String name) {
    return 'क्या आप \"$name\" को अपने सेव किए गए कलेक्शन से हटाना चाहते हैं?';
  }

  @override
  String itemsCount(int count) {
    return '$count आइटम';
  }

  @override
  String selectedCount(int count) {
    return '$count चुने गए';
  }

  @override
  String get useSelectedItems => 'चुने गए आइटम इस्तेमाल करें';

  @override
  String get useSelectedItem => 'चुना गया आइटम इस्तेमाल करें';

  @override
  String get noMediaSelected => 'कोई मीडिया नहीं चुना गया';

  @override
  String itemsSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count आइटम चुने गए',
      one: '$count आइटम चुना गया',
    );
    return '$_temp0';
  }

  @override
  String get images => 'इमेज';

  @override
  String get files => 'फ़ाइलें';

  @override
  String tapToAttachFilesForSection(String actionLabel) {
    return 'इस सेक्शन में फ़ाइलें जोड़ने के लिए $actionLabel पर टैप करें।';
  }

  @override
  String get locked => 'लॉक';

  @override
  String get notStarted => 'शुरू नहीं हुआ';

  @override
  String get inProgressTitle => 'प्रगति में';

  @override
  String get needsAttention => 'ध्यान देने की ज़रूरत';

  @override
  String get sessionState => 'सेशन की स्थिति';

  @override
  String get readyInSession => 'सेशन में तैयार';

  @override
  String get savingDraft => 'ड्राफ़्ट सेव हो रहा है...';

  @override
  String get draftSaved => 'ड्राफ़्ट सेव हो गया';

  @override
  String savedAt(String time) {
    return '$time पर सेव किया गया';
  }

  @override
  String get draftSaveFailed => 'ड्राफ़्ट सेव नहीं हुआ';

  @override
  String get sessionOnly => 'केवल सेशन';

  @override
  String get searchLocationHint => 'लोकेशन खोजें...';

  @override
  String deleteCourtConfirmation(String courtName) {
    return 'क्या आप वाकई \"$courtName\" को हटाना चाहते हैं? यह कार्रवाई वापस नहीं ली जा सकती।';
  }

  @override
  String courtDeletedSuccessfully(String courtName) {
    return '\"$courtName\" सफलतापूर्वक हटा दिया गया।';
  }

  @override
  String get unnamedCourt => 'बिना नाम का कोर्ट';

  @override
  String slotCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count स्लॉट',
      one: '$count स्लॉट',
    );
    return '$_temp0';
  }

  @override
  String get saveChangesAndExit => 'बदलाव सेव करके बाहर निकलें?';

  @override
  String get courtSetupProgressSavedBeforeHome =>
      'होम पर लौटने से पहले आपकी कोर्ट सेटअप की मौजूदा प्रगति सेव हो जाएगी।';

  @override
  String get saveAndGoHome => 'सेव करें और होम जाएं';

  @override
  String get stayHere => 'यहीं रहें';

  @override
  String get enterCourtNameHelper =>
      'कोर्ट का नाम डालें। आप इसे बाद में बदल सकते हैं। \nकोर्ट के लिए सही और मानक नाम का इस्तेमाल करें।';

  @override
  String stepNumber(int section, int substep) {
    return 'चरण $section.$substep';
  }

  @override
  String get enterFirstCourtNameHelper =>
      'अपने पहले कोर्ट का नाम डालें। आप इसे बाद में बदल सकते हैं।\nकोर्ट के लिए सही और मानक नाम का इस्तेमाल करें।';

  @override
  String get courtSetupSentenceCase => 'स्पोर्ट्स कोर्ट सेटअप';

  @override
  String get futsalSetup => 'स्पोर्ट्स वेन्यू सेटअप';

  @override
  String get courtDetailsAndBookingSetup =>
      'स्पोर्ट्स कोर्ट विवरण और बुकिंग सेटअप';

  @override
  String get businessProfileAndLocation =>
      'स्पोर्ट्स वेन्यू प्रोफ़ाइल और लोकेशन';

  @override
  String futsalStatusLabel(String status) {
    return 'स्पोर्ट्स वेन्यू $status';
  }

  @override
  String courtCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count स्पोर्ट्स कोर्ट',
      one: '$count स्पोर्ट्स कोर्ट',
    );
    return '$_temp0';
  }

  @override
  String get onboardingProgressSavedBeforeHome =>
      'होम पर लौटने से पहले आपकी ऑनबोर्डिंग की मौजूदा प्रगति सेव हो जाएगी।';

  @override
  String get loadingCourtTypes => 'कोर्ट के प्रकार लोड हो रहे हैं...';

  @override
  String get loadingMatchFormats => 'मैच फ़ॉर्मेट लोड हो रहे हैं...';

  @override
  String get playerFacingFacilitiesAtCourt =>
      'इस कोर्ट पर खिलाड़ियों के लिए उपलब्ध सुविधाएं।';

  @override
  String get courtSpecificServicesAndEquipment =>
      'कोर्ट से जुड़ी सेवाएं और उपकरण।';

  @override
  String get noFacilitiesAvailableRightNow =>
      'अभी कोई सुविधा उपलब्ध नहीं है। कृपया बाद में फिर कोशिश करें।';

  @override
  String get noAmenitiesAvailableRightNow =>
      'अभी कोई सुविधा उपलब्ध नहीं है। कृपया बाद में फिर कोशिश करें।';

  @override
  String selectedOfTotal(int selected, int total) {
    return '$selected/$total चुने गए';
  }

  @override
  String get addNew => 'नया जोड़ें';

  @override
  String get addPaymentQrs => 'पेमेंट QR जोड़ें';

  @override
  String get youCanAddOneMoreQr => 'आप 1 और QR जोड़ सकते हैं।';

  @override
  String youCanAddUpToMoreQrs(int remaining) {
    return 'आप $remaining और QR तक जोड़ सकते हैं।';
  }

  @override
  String courtQrLimitReached(int max, int remaining) {
    String _temp0 = intl.Intl.pluralLogic(
      remaining,
      locale: localeName,
      other: 'सिर्फ़ पहले $remaining जोड़े गए',
      one: 'सिर्फ़ पहला $remaining जोड़ा गया',
    );
    return 'एक कोर्ट में $max QR हो सकते हैं। $_temp0।';
  }

  @override
  String get enterTheAdvanceAmount => 'एडवांस राशि डालें।';

  @override
  String get amountMustBeGreaterThanZero => 'राशि शून्य से ज़्यादा होनी चाहिए।';

  @override
  String flatAmountCannotExceedBasePriceOf(String base) {
    return 'फ़्लैट राशि बेस कीमत ($base) से ज़्यादा नहीं हो सकती।';
  }

  @override
  String minimumPercentUpTo100(String percent) {
    return 'न्यूनतम $percent%, 100% तक';
  }

  @override
  String get enterFlatAdvanceAmount => 'फ़्लैट एडवांस राशि डालें';

  @override
  String fromAmountToAmount(String from, String to) {
    return '$from से $to तक';
  }

  @override
  String get enterAdvanceAmount => 'एडवांस राशि डालें';

  @override
  String everyCourtCollectsAdvance(String percent) {
    return 'बुकिंग कन्फ़र्म होने से पहले हर कोर्ट कम से कम $percent% एडवांस लेता है।';
  }

  @override
  String get advancePercentageLabel => 'एडवांस प्रतिशत (%)';

  @override
  String get advanceAmount => 'एडवांस राशि';

  @override
  String get removeQr => 'QR हटाएं';

  @override
  String get removePaymentQrPrompt => 'इस पेमेंट QR को कोर्ट से हटाएं?';

  @override
  String get addQrForEachWalletOrBank =>
      'जिन वॉलेट या बैंक से आप पेमेंट लेते हैं, हर एक का QR जोड़ें। खिलाड़ी इनमें से किसी से भी पेमेंट कर सकते हैं।';

  @override
  String qrNumber(int number) {
    return 'QR $number';
  }

  @override
  String tapToViewLabel(String label) {
    return '$label, देखने के लिए टैप करें';
  }

  @override
  String get uploadQr => 'QR अपलोड करें';

  @override
  String get addQr => 'QR जोड़ें';

  @override
  String get noBookingDays => 'कोई बुकिंग दिन नहीं';

  @override
  String get enterSlotLabel => 'स्लॉट का लेबल डालें।';

  @override
  String get selectAtLeastOneBookingDay => 'कम से कम एक बुकिंग दिन चुनें।';

  @override
  String get selectBothStartAndEndTime =>
      'शुरू और खत्म होने का समय, दोनों चुनें।';

  @override
  String get editSlot => 'स्लॉट एडिट करें';

  @override
  String get bookingDays => 'बुकिंग के दिन';

  @override
  String get updateSlot => 'स्लॉट अपडेट करें';

  @override
  String get untitledSlot => 'बिना नाम का स्लॉट';

  @override
  String get timeNotSet => 'समय सेट नहीं है';

  @override
  String get everyDay => 'हर दिन';

  @override
  String get addHoliday => 'छुट्टी जोड़ें';

  @override
  String get addClosedDate => 'बंद तारीख जोड़ें';

  @override
  String basePriceLabel(String price) {
    return 'बेस $price';
  }

  @override
  String weekendPriceLabel(String price) {
    return 'वीकेंड $price';
  }

  @override
  String holidayPriceLabel(String price) {
    return 'छुट्टी $price';
  }

  @override
  String discountPriceLabel(String price) {
    return 'छूट $price';
  }

  @override
  String customDatesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count कस्टम तारीखें',
      one: '$count कस्टम तारीख',
    );
    return '$_temp0';
  }

  @override
  String get noSpecialPricingSet => 'कोई स्पेशल प्राइसिंग सेट नहीं';

  @override
  String get discountPercentLabel => 'छूट %';

  @override
  String get discountPrice => 'छूट वाली कीमत';

  @override
  String get closureType => 'बंद का प्रकार';

  @override
  String get january => 'जनवरी';

  @override
  String get february => 'फ़रवरी';

  @override
  String get march => 'मार्च';

  @override
  String get april => 'अप्रैल';

  @override
  String get may => 'मई';

  @override
  String get june => 'जून';

  @override
  String get july => 'जुलाई';

  @override
  String get august => 'अगस्त';

  @override
  String get september => 'सितंबर';

  @override
  String get october => 'अक्टूबर';

  @override
  String get november => 'नवंबर';

  @override
  String get december => 'दिसंबर';

  @override
  String get periodWeek => 'हफ़्ता';

  @override
  String get periodMonth => 'महीना';

  @override
  String get periodYear => 'साल';

  @override
  String get periodCustom => 'कस्टम';

  @override
  String get bookingStatuses => 'बुकिंग स्टेटस';

  @override
  String get revenueTrend => 'रेवेन्यू ट्रेंड';

  @override
  String get bookingOverviewTitle => 'बुकिंग ओवरव्यू';

  @override
  String get snapshot => 'झलक';

  @override
  String get netEarnings => 'शुद्ध कमाई';

  @override
  String get performanceByVenue => 'वेन्यू के अनुसार प्रदर्शन';

  @override
  String get topCourts => 'टॉप कोर्ट';

  @override
  String get topCustomers => 'टॉप ग्राहक';

  @override
  String get bookedHours => 'बुक किए गए घंटे';

  @override
  String get bookedHrs => 'बुक घंटे';

  @override
  String get noVenueActivityInPeriod =>
      'इस अवधि में वेन्यू पर कोई गतिविधि नहीं।';

  @override
  String get twelveAm => '12 AM';

  @override
  String get elevenPm => '11 PM';

  @override
  String get overheadsAndProcessing => 'ओवरहेड + प्रोसेसिंग';

  @override
  String get acrossAllPaidSlots => 'सभी पेड स्लॉट में';

  @override
  String get ofAvailableCourtHours => 'उपलब्ध कोर्ट घंटों में से';

  @override
  String avgNpr(String amount) {
    return 'औसत NPR $amount';
  }

  @override
  String avgPerBooking(String amount) {
    return 'औसत $amount / बुकिंग';
  }

  @override
  String bookingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बुकिंग',
      one: '$count बुकिंग',
    );
    return '$_temp0';
  }

  @override
  String rowCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पंक्तियाँ',
      one: '$count पंक्ति',
    );
    return '$_temp0';
  }

  @override
  String daysShort(int days) {
    return '$days दिन';
  }

  @override
  String totalBookingsCount(int total) {
    return 'कुल $total बुकिंग';
  }

  @override
  String vsPreviousPeriod(String amount) {
    return 'पिछली अवधि के $amount की तुलना में';
  }

  @override
  String paidCount(int count) {
    return '$count भुगतान हुए';
  }

  @override
  String percentOfBookings(String percent) {
    return 'बुकिंग का $percent%';
  }

  @override
  String get allDates => 'सभी तारीखें';

  @override
  String get dateModeDay => 'दिन';

  @override
  String get dateModeRange => 'रेंज';

  @override
  String get noInternetCheckNetwork =>
      'इंटरनेट कनेक्शन नहीं है। अपना नेटवर्क जांचें और फिर कोशिश करें।';

  @override
  String get somethingWentWrongLoadingBookings =>
      'बुकिंग लोड करते समय कुछ गलत हो गया। कृपया फिर कोशिश करें।';

  @override
  String get couldNotLoadAccountForBookings =>
      'हम आपके अकाउंट की जानकारी लोड नहीं कर सके, इसलिए आपकी बुकिंग नहीं दिखाई जा सकतीं।';

  @override
  String get accountRoleMissingForBookings =>
      'आपके अकाउंट का रोल मौजूद नहीं है, इसलिए हम नहीं बता सकते कि कौन-सी बुकिंग दिखानी हैं।';

  @override
  String get searchVenueCourtOrBookingId => 'वेन्यू, कोर्ट या बुकिंग ID खोजें';

  @override
  String get searchCourtPlayerOrBookingId =>
      'कोर्ट, खिलाड़ी या बुकिंग ID खोजें';

  @override
  String get failedToLoadBookings => 'बुकिंग लोड नहीं हो सकीं।';

  @override
  String get failedToLoadFutsalBookings => 'फुटसल बुकिंग लोड नहीं हो सकीं।';

  @override
  String get failedToLoadRecentBookings => 'हाल की बुकिंग लोड नहीं हो सकीं।';

  @override
  String searchedLatestBookings(int count, int total) {
    return '$total में से नवीनतम $count बुकिंग खोजी गईं।';
  }

  @override
  String get searchOlderBookings => 'पुरानी बुकिंग खोजें';

  @override
  String get noMatchingBookings => 'कोई मिलती-जुलती बुकिंग नहीं';

  @override
  String get noBookingsYet => 'अभी तक कोई बुकिंग नहीं';

  @override
  String get noFutsalBookingsYet => 'अभी तक कोई फुटसल बुकिंग नहीं';

  @override
  String get upcomingCourtBookingsAppearHere =>
      'आपकी आने वाली कोर्ट बुकिंग यहां दिखेंगी।';

  @override
  String get venueBookingsAppearHere =>
      'आपके वेन्यू पर की गई बुकिंग यहां दिखेंगी।';

  @override
  String get tryDifferentSearchOrDateRange =>
      'कोई दूसरी खोज या तारीख रेंज आज़माएं।';

  @override
  String get couldNotLoadMoreRetry => 'और लोड नहीं हो सका। फिर कोशिश करें';

  @override
  String get loadMoreBookings => 'और बुकिंग लोड करें';

  @override
  String get products => 'प्रोडक्ट';

  @override
  String get addProducts => 'प्रोडक्ट जोड़ें';

  @override
  String get recurring => 'रिकरिंग';

  @override
  String get unknown => 'अज्ञात';

  @override
  String get monthShortJan => 'जन';

  @override
  String get monthShortFeb => 'फ़र';

  @override
  String get monthShortMar => 'मार्च';

  @override
  String get monthShortApr => 'अप्रै';

  @override
  String get monthShortMay => 'मई';

  @override
  String get monthShortJun => 'जून';

  @override
  String get monthShortJul => 'जुला';

  @override
  String get monthShortAug => 'अग';

  @override
  String get monthShortSep => 'सित';

  @override
  String get monthShortOct => 'अक्टू';

  @override
  String get monthShortNov => 'नव';

  @override
  String get monthShortDec => 'दिस';

  @override
  String get editDateFilter => 'तारीख फ़िल्टर बदलें';

  @override
  String get nearestFirst => 'नज़दीकी तारीख पहले';

  @override
  String get oldestFirst => 'पुराने पहले';

  @override
  String get everyBookingShownWhateverDate =>
      'तारीख कोई भी हो, हर बुकिंग दिखाई जाती है।';

  @override
  String get last7Days => 'पिछले 7 दिन';

  @override
  String get last30Days => 'पिछले 30 दिन';

  @override
  String get any => 'कोई भी';

  @override
  String get ratingPoor => 'खराब';

  @override
  String get ratingFair => 'ठीक-ठाक';

  @override
  String get ratingGood => 'अच्छा';

  @override
  String get ratingGreat => 'बहुत अच्छा';

  @override
  String get ratingExcellent => 'शानदार';

  @override
  String get howWasYourGame => 'आपका गेम कैसा रहा?';

  @override
  String get ratingHelpsOtherPlayers =>
      'आपकी रेटिंग से दूसरे खिलाड़ियों को वेन्यू चुनने में मदद मिलती है।';

  @override
  String get pickStarRatingFirst => 'पहले स्टार रेटिंग चुनें।';

  @override
  String get yourReview => 'आपका रिव्यू';

  @override
  String get reviewHint => 'कोर्ट की हालत, सुविधाएं, सब कैसा रहा…';

  @override
  String get writeAFewWordsAboutVenue => 'वेन्यू के बारे में कुछ शब्द लिखें।';

  @override
  String get aLittleMoreDetailPlease => 'कृपया थोड़ा और विवरण दें।';

  @override
  String get submitReview => 'रिव्यू सबमिट करें';

  @override
  String get youReviewedThisBooking => 'आपने इस बुकिंग का रिव्यू किया है';

  @override
  String get checkingYourReview => 'आपका रिव्यू जांचा जा रहा है…';

  @override
  String daysAgo(int days) {
    return '$days दिन पहले';
  }

  @override
  String hoursAgo(int hours) {
    return '$hours घंटे पहले';
  }

  @override
  String minutesAgo(int minutes) {
    return '$minutes मिनट पहले';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutes मि';
  }

  @override
  String hoursShortHr(int hours) {
    return '$hours घंटा';
  }

  @override
  String timeAgo(String value) {
    return '$value पहले';
  }

  @override
  String timeIn(String value) {
    return '$value में';
  }

  @override
  String fromDateLabel(String date) {
    return '$date से';
  }

  @override
  String untilDateLabel(String date) {
    return '$date तक';
  }

  @override
  String noStatusBookingsMatch(String status) {
    return 'आपकी खोज या तारीख सीमा से कोई $status बुकिंग मेल नहीं खाती।';
  }

  @override
  String youHaveNoStatusBookings(String status) {
    return 'आपकी कोई $status बुकिंग नहीं है।';
  }

  @override
  String typedBooking(String type) {
    return '$type बुकिंग';
  }

  @override
  String reviewStatus(String status) {
    return 'रिव्यू $status';
  }

  @override
  String refNumber(String ref) {
    return 'रेफ़ #$ref';
  }

  @override
  String get paidAtCounter => 'काउंटर पर भुगतान किया गया';

  @override
  String get couldNotReadCandidatesFromServer =>
      'सर्वर से कैंडिडेट नहीं पढ़े जा सके।';

  @override
  String get enterAmountLikeExample => '1200 या 1200.50 जैसी राशि डालें।';

  @override
  String get enterAmountGreaterThanZero => 'शून्य से ज़्यादा राशि डालें।';

  @override
  String get bookForCustomer => 'ग्राहक के लिए बुकिंग करें';

  @override
  String get bookForCustomerIntro =>
      'वेन्यू और ग्राहक की जानकारी डालें, फिर तारीख और समय चुनें। पेमेंट सबसे आखिर में होगा।';

  @override
  String get noVenuesToBookYet => 'बुक करने के लिए अभी कोई वेन्यू नहीं';

  @override
  String get noVenuesToBookYetMessage =>
      'कोर्ट वाला वेन्यू अप्रूव होने के बाद, आप यहां उसकी वॉक-इन बुकिंग ले सकते हैं।';

  @override
  String get selectAVenueDot => 'वेन्यू चुनें।';

  @override
  String get customerDetails => 'ग्राहक विवरण';

  @override
  String get enterCustomerPhoneNumber => 'ग्राहक का फ़ोन नंबर डालें';

  @override
  String get bookingDetailsSentenceCase => 'बुकिंग विवरण';

  @override
  String get totalAmountNpr => 'कुल राशि (NPR)';

  @override
  String get leaveBlankToUseSlotPrices =>
      'स्लॉट की कीमत इस्तेमाल करने के लिए खाली छोड़ें';

  @override
  String get nextSelectDateAndTimeSlot =>
      'अब, उपलब्ध तारीख और टाइम स्लॉट चुनें।';

  @override
  String get noExistingCandidateFound =>
      'कोई मौजूदा कैंडिडेट नहीं मिला। इस बुकिंग में नए ग्राहक का विवरण इस्तेमाल होगा।';

  @override
  String get continueToSlotSelection => 'स्लॉट चुनने के लिए आगे बढ़ें';

  @override
  String get dueAmountCollectedSuccessfully => 'बकाया राशि सफलतापूर्वक ली गई।';

  @override
  String get couldNotCollectDueAmount => 'बकाया राशि नहीं ली जा सकी।';

  @override
  String get vendorInfoUnavailableForMessaging =>
      'मैसेज भेजने के लिए वेंडर की जानकारी उपलब्ध नहीं है।';

  @override
  String get customerInfoUnavailableForMessaging =>
      'मैसेज भेजने के लिए ग्राहक की जानकारी उपलब्ध नहीं है।';

  @override
  String get thanksForReviewingBooking =>
      'इस बुकिंग का रिव्यू करने के लिए धन्यवाद।';

  @override
  String get couldNotLoadLatestBookingDetails =>
      'बुकिंग की ताज़ा जानकारी लोड नहीं हो सकी।';

  @override
  String get bookingInformation => 'बुकिंग जानकारी';

  @override
  String get paymentSummary => 'पेमेंट सारांश';

  @override
  String get toCollect => 'लेना बाकी';

  @override
  String get dueAmount => 'बकाया राशि';

  @override
  String get collectDue => 'बकाया लें';

  @override
  String get unknownCustomer => 'अज्ञात ग्राहक';

  @override
  String get bookingTotal => 'बुकिंग कुल';

  @override
  String get grandTotal => 'कुल योग';

  @override
  String get includesProductsSold => 'बेचे गए प्रोडक्ट शामिल';

  @override
  String get payments => 'पेमेंट';

  @override
  String get submittedPaymentScreenshot => 'जमा किया गया पेमेंट स्क्रीनशॉट';

  @override
  String get noPaymentScreenshot => 'कोई पेमेंट स्क्रीनशॉट नहीं';

  @override
  String get screenshotUnavailable => 'स्क्रीनशॉट उपलब्ध नहीं';

  @override
  String get noScreenshotWasSubmitted => 'कोई स्क्रीनशॉट जमा नहीं किया गया';

  @override
  String discountWithCode(String code) {
    return 'छूट ($code)';
  }

  @override
  String productsItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count आइटम',
      one: '$count आइटम',
    );
    return 'प्रोडक्ट ($_temp0)';
  }

  @override
  String paymentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पेमेंट',
      one: '$count पेमेंट',
    );
    return '$_temp0';
  }

  @override
  String recurrenceSeriesBooking(String recurrence) {
    return '$recurrence · सीरीज़ बुकिंग';
  }

  @override
  String get productsSubtotal => 'प्रोडक्ट सबटोटल';

  @override
  String get product => 'प्रोडक्ट';

  @override
  String get addMoreProducts => 'और प्रोडक्ट जोड़ें';

  @override
  String get productsAddedToBooking => 'प्रोडक्ट बुकिंग में जोड़ दिए गए।';

  @override
  String get couldNotAddProductsTryAgain =>
      'प्रोडक्ट नहीं जोड़े जा सके। कृपया फिर कोशिश करें।';

  @override
  String get couldNotLoadProducts => 'प्रोडक्ट लोड नहीं हो सके';

  @override
  String get noProductsForBooking => 'आपके पास कोई प्रोडक्ट नहीं है';

  @override
  String get addProductFirst =>
      'कृपया पहले प्रोडक्ट जोड़ें। फिर उसे इस बुकिंग में जोड़ सकते हैं।';

  @override
  String get goToProducts => 'प्रोडक्ट पर जाएँ';

  @override
  String get noProductsAvailable => 'कोई प्रोडक्ट उपलब्ध नहीं';

  @override
  String get venueHasNoActiveProducts =>
      'इस वेन्यू पर अभी बेचने के लिए कोई एक्टिव प्रोडक्ट नहीं है।';

  @override
  String get sellAddOnsForBooking =>
      'इस बुकिंग के लिए पानी, ड्रिंक्स और ऐड-ऑन बेचें।';

  @override
  String get collectedRemainingDueInPerson => 'बकाया राशि खुद आकर ली गई';

  @override
  String get collectDueAmount => 'बकाया राशि लें';

  @override
  String get amount => 'राशि';

  @override
  String get enterCollectedAmount => 'ली गई राशि डालें';

  @override
  String get howWasDueAmountCollected => 'बकाया राशि कैसे ली गई?';

  @override
  String get completeBooking => 'बुकिंग पूरी करें';

  @override
  String get completeBookingDescription =>
      'पेमेंट जांचें और दर्ज करें कि यह कैसे लिया गया। इसे वापस नहीं बदला जा सकता।';

  @override
  String get discountAmount => 'छूट राशि';

  @override
  String get discountAmountHint => 'जैसे 100';

  @override
  String get amountReceivedNowNpr => 'अभी मिली राशि (NPR)';

  @override
  String get enterAmountForEachPayment =>
      'हर पेमेंट की राशि डालें, या उसे हटा दें।';

  @override
  String get collectingNow => 'अभी ली जा रही';

  @override
  String get payableAfterDiscount => 'छूट के बाद देय';

  @override
  String get remainingDue => 'बाकी बकाया';

  @override
  String get bookingPayment => 'बुकिंग पेमेंट';

  @override
  String get alreadyPaid => 'पहले ही भुगतान किया';

  @override
  String get extraItems => 'अतिरिक्त आइटम';

  @override
  String get noExtraItemsOnBooking =>
      'इस बुकिंग में कोई अतिरिक्त आइटम नहीं है।';

  @override
  String get extraItemsTotal => 'अतिरिक्त आइटम कुल';

  @override
  String get totalToCollect => 'कुल लेना बाकी';

  @override
  String get add => 'जोड़ें';

  @override
  String qtyCount(int quantity) {
    return 'मात्रा $quantity';
  }

  @override
  String productNumber(Object id) {
    return 'प्रोडक्ट #$id';
  }

  @override
  String itemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count आइटम',
      one: '$count आइटम',
    );
    return '$_temp0';
  }

  @override
  String addToBookingCount(int count) {
    return 'बुकिंग में जोड़ें ($count)';
  }

  @override
  String amountCannotExceed(String amount) {
    return 'राशि $amount से ज़्यादा नहीं हो सकती';
  }

  @override
  String remainsDueForCompletedBooking(String amount) {
    return 'इस पूरी हुई बुकिंग के $amount अभी बाकी हैं।';
  }

  @override
  String collectAmount(String amount) {
    return '$amount लें';
  }

  @override
  String typeReceivedNpr(String type) {
    return '$type प्राप्त (NPR)';
  }

  @override
  String addPaymentType(String type) {
    return '$type जोड़ें';
  }

  @override
  String moreThanAmountDue(String amount) {
    return 'देय राशि ($amount) से ज़्यादा।';
  }

  @override
  String get aYearAgo => 'एक साल पहले';

  @override
  String yearsAgo(int years) {
    return '$years साल पहले';
  }

  @override
  String get aMonthAgo => 'एक महीने पहले';

  @override
  String monthsAgo(int months) {
    return '$months महीने पहले';
  }

  @override
  String get relativeYesterday => 'कल';

  @override
  String get anHourAgo => 'एक घंटे पहले';

  @override
  String get relativeJustNow => 'अभी-अभी';

  @override
  String get twoWeeks => '2 हफ़्ते';

  @override
  String get oneMonth => '1 महीना';

  @override
  String get twoMonths => '2 महीने';

  @override
  String get threeMonths => '3 महीने';

  @override
  String get weekdayMon => 'सोम';

  @override
  String get weekdayTue => 'मंगल';

  @override
  String get weekdayWed => 'बुध';

  @override
  String get weekdayThu => 'गुरु';

  @override
  String get weekdayFri => 'शुक्र';

  @override
  String get weekdaySat => 'शनि';

  @override
  String get weekdaySun => 'रवि';

  @override
  String get monday => 'सोमवार';

  @override
  String get tuesday => 'मंगलवार';

  @override
  String get wednesday => 'बुधवार';

  @override
  String get thursday => 'गुरुवार';

  @override
  String get friday => 'शुक्रवार';

  @override
  String get saturday => 'शनिवार';

  @override
  String get sunday => 'रविवार';

  @override
  String get unavailable => 'उपलब्ध नहीं';

  @override
  String get couldNotLoadVenueCourts =>
      'वेन्यू के कोर्ट लोड नहीं हो सके। कृपया फिर कोशिश करें।';

  @override
  String get couldNotParseCourtSlotsFromServer =>
      'सर्वर से कोर्ट स्लॉट पढ़े नहीं जा सके।';

  @override
  String get couldNotCreateCourtSlot => 'कोर्ट स्लॉट नहीं बनाया जा सका।';

  @override
  String get couldNotSaveCourtSlot => 'कोर्ट स्लॉट सेव नहीं हो सका।';

  @override
  String get couldNotDeleteCourtSlot => 'कोर्ट स्लॉट डिलीट नहीं हो सका।';

  @override
  String get notSpecified => 'नहीं बताया गया';

  @override
  String playersCountTitle(int count) {
    return '$count खिलाड़ी';
  }

  @override
  String checkOutVenueOnHamroFutsal(String name) {
    return 'Hamro Futsal पर $name देखें।';
  }

  @override
  String startingFrom(String price) {
    return '$price से शुरू';
  }

  @override
  String distanceInMeters(Object meters) {
    return '$meters मी';
  }

  @override
  String distanceInKm(Object km) {
    return '$km कि.मी.';
  }

  @override
  String get thatIsEveryReview => 'बस इतने ही रिव्यू हैं।';

  @override
  String get noReviewsYet => 'अभी तक कोई रिव्यू नहीं';

  @override
  String get playHereAndBeFirstToReview =>
      'यहां खेलें और रिव्यू देने वाले पहले व्यक्ति बनें।';

  @override
  String get choosePreferredTime => 'पसंदीदा समय चुनें';

  @override
  String fromPrice(String price) {
    return '$price से';
  }

  @override
  String sessionsCount(int count) {
    return '$count सेशन';
  }

  @override
  String saveAmountSuffix(String amount) {
    return ' · $amount की बचत';
  }

  @override
  String get oneReview => '1 रिव्यू';

  @override
  String reviewsCount(int count) {
    return '$count रिव्यू';
  }

  @override
  String get anonymous => 'गुमनाम';

  @override
  String viewAllCount(int count) {
    return 'सभी देखें ($count)';
  }

  @override
  String everyWeekdaysSameTime(String weekdays) {
    return 'हर $weekdays · वही समय';
  }

  @override
  String get repeatWeeklyOnTheDaysYouChoose =>
      'आपके चुने गए दिनों पर हर हफ़्ते दोहराएं';

  @override
  String sessionsDateRange(int count, String first, String last) {
    return '$count सेशन · $first → $last';
  }

  @override
  String get someDatesAreUnavailable => 'कुछ तारीखें उपलब्ध नहीं हैं';

  @override
  String availableUnavailableCount(int available, int unavailable) {
    return '$available उपलब्ध · $unavailable उपलब्ध नहीं';
  }

  @override
  String allDatesAvailable(int count) {
    return 'सभी $count तारीखें उपलब्ध';
  }

  @override
  String totalSessions(int count) {
    return 'कुल · $count सेशन';
  }

  @override
  String get unavailableDatesNotChargedSkipped =>
      'उपलब्ध न होने वाली तारीखों का चार्ज नहीं लगेगा और उन्हें छोड़ दिया जाएगा।';

  @override
  String saveAmount(String amount) {
    return '$amount बचाएँ';
  }

  @override
  String totalLowercaseSessions(int count) {
    return 'कुल · $count सेशन';
  }

  @override
  String get selectATimeSlotToContinue => 'आगे बढ़ने के लिए टाइम स्लॉट चुनें';

  @override
  String courtEveryWeekdaysAtTime(String court, String weekdays, String time) {
    return '$court · हर $weekdays · $time';
  }

  @override
  String get selectSlot => 'स्लॉट चुनें';

  @override
  String get hamroFutsalPvtLtd => 'Hamro Futsal Pvt. Ltd.';

  @override
  String get paymentAmountNotReady =>
      'पेमेंट राशि अभी तैयार नहीं है। कृपया फिर कोशिश करें।';

  @override
  String receiptAcceptedForManualVerification(int score) {
    return 'रसीद मैनुअल वेरिफ़िकेशन के लिए स्वीकार की गई (स्कोर: $score%)।';
  }

  @override
  String get pleaseUploadYourPaymentProof =>
      'कृपया अपना पेमेंट प्रूफ़ अपलोड करें।';

  @override
  String get pleaseAcceptTheBookingTerms =>
      'कृपया बुकिंग की शर्तें स्वीकार करें।';

  @override
  String get onlineQrProofAttached => 'ऑनलाइन (QR) · प्रूफ़ संलग्न';

  @override
  String get couldNotCreateBooking =>
      'बुकिंग नहीं हो सकी। कृपया फिर कोशिश करें।';

  @override
  String get bookingSummary => 'बुकिंग सारांश';

  @override
  String get applyCoupon => 'कूपन लगाएं';

  @override
  String get priceDetails => 'कीमत का विवरण';

  @override
  String get confirmedByVenue => 'वेन्यू द्वारा कन्फ़र्म';

  @override
  String totalRsAmount(String amount) {
    return 'कुल Rs $amount';
  }

  @override
  String get totalDash => 'कुल —';

  @override
  String get confirmingEllipsis => 'कन्फ़र्म हो रहा है…';

  @override
  String get starts => 'शुरू';

  @override
  String upToPlayers(int count) {
    return '$count तक';
  }

  @override
  String weeklyRecurrenceSessions(String recurrence, int sessions) {
    return 'साप्ताहिक · $recurrence · $sessions सेशन';
  }

  @override
  String appliedSavedRs(String amount) {
    return 'लागू · Rs $amount बचे';
  }

  @override
  String minusRsAmount(String amount) {
    return '- Rs $amount';
  }

  @override
  String get couldNotCalculateThePrice => 'कीमत की गणना नहीं हो सकी';

  @override
  String get slotCouldNotBeHeldTryAgain =>
      'स्लॉट होल्ड नहीं हो सका। कृपया फिर कोशिश करें।';

  @override
  String get estimatedTotal => 'अनुमानित कुल';

  @override
  String get venueConfirmsFinalPriceAndAdvance =>
      'वेन्यू आपकी बुकिंग के साथ अंतिम कीमत और एडवांस कन्फ़र्म करता है।';

  @override
  String get calculatingFinalPriceAndAdvance =>
      'अंतिम कीमत और एडवांस की गणना हो रही है…';

  @override
  String get oneSession => '1 सेशन';

  @override
  String get checkingPaymentReceipt => 'पेमेंट रसीद जांची जा रही है…';

  @override
  String attachedWithSize(String size) {
    return 'जोड़ा गया · $size';
  }

  @override
  String get payExactAmountNote =>
      'कृपया अपनी बुकिंग के लिए दिखाई गई सटीक राशि का भुगतान करें।';

  @override
  String get uploadClearReceiptScreenshotNote =>
      'पेमेंट पूरा करने के बाद, पेमेंट कन्फ़र्मेशन रसीद का साफ़ स्क्रीनशॉट अपलोड करें।';

  @override
  String get incorrectPaymentMayBeCancelledNote =>
      'गलत पेमेंट राशि या अस्पष्ट/अमान्य स्क्रीनशॉट वाली बुकिंग रद्द की जा सकती हैं।';

  @override
  String bookingRequestSentDetails(
    String court,
    String time,
    String advance,
    String balance,
  ) {
    return '$court · $time\nआपका Rs $advance का एडवांस वेरिफ़ाई होते ही हम कन्फ़र्म करेंगे। बाकी Rs $balance बाद में देना होगा।';
  }

  @override
  String get bookingConfirmedSuccessfully =>
      'बुकिंग सफलतापूर्वक कन्फ़र्म हो गई।';

  @override
  String get couldNotCheckAvailabilityForSelectedDates =>
      'चुनी गई तारीखों की उपलब्धता जांची नहीं जा सकी।';

  @override
  String get couldNotLoadSlotsForThisDate =>
      'इस तारीख के स्लॉट लोड नहीं हो सके।';

  @override
  String get forTheSelectedTime => 'चुने गए समय के लिए';

  @override
  String get allCourtsForThisDate => 'इस तारीख के सभी कोर्ट';

  @override
  String get noCourtsAvailableForDateAndTime =>
      'इस तारीख और समय पर कोई कोर्ट उपलब्ध नहीं है।';

  @override
  String get noCourtsAvailableForDate =>
      'इस तारीख पर कोई कोर्ट उपलब्ध नहीं है।';

  @override
  String get noneOfTheseDatesAreAvailable =>
      'इनमें से कोई भी तारीख उपलब्ध नहीं है। कृपया कोई दूसरी तारीख या टाइम स्लॉट चुनें।';

  @override
  String showingNearestAvailability(String hasType, String fallbackType) {
    String _temp0 = intl.Intl.selectLogic(hasType, {
      'true': 'हमें मिली सबसे नज़दीकी उपलब्धता दिखा रहे हैं ($fallbackType)।',
      'other': 'हमें मिली सबसे नज़दीकी उपलब्धता दिखा रहे हैं।',
    });
    return '$_temp0';
  }

  @override
  String get zeroCourts => '0 कोर्ट';

  @override
  String availableOfTotal(int available, int total) {
    return '$total में से $available उपलब्ध';
  }

  @override
  String get oneOtherPersonViewingThisDate =>
      '1 और व्यक्ति यह तारीख देख रहा है';

  @override
  String othersViewingThisDate(int count) {
    return '$count अन्य लोग यह तारीख देख रहे हैं';
  }

  @override
  String get someSessionsAreUnavailable => 'कुछ सेशन उपलब्ध नहीं हैं';

  @override
  String get slotIsAvailable => 'स्लॉट उपलब्ध है';

  @override
  String allSessionsAvailable(int total) {
    return 'सभी $total सेशन उपलब्ध';
  }

  @override
  String get slotIsNotAvailable => 'स्लॉट उपलब्ध नहीं है';

  @override
  String noneOfTheSessionsAvailable(int total) {
    return '$total सेशन में से कोई भी उपलब्ध नहीं है';
  }

  @override
  String get sessionNoun => 'सेशन';

  @override
  String sessionsUnavailableSummary(String taken, int available, int total) {
    return '$taken उपलब्ध नहीं · $total में से $available उपलब्ध';
  }

  @override
  String atTimeSuffix(String time) {
    return ' $time पर';
  }

  @override
  String scheduleDatesAlreadyTaken(String at) {
    return 'इस शेड्यूल की एक या ज़्यादा तारीखें$at पहले से बुक हैं। कृपया दूसरी तारीख या समय चुनें।';
  }

  @override
  String thisDateIsFree(String at) {
    return 'यह तारीख$at खाली है।';
  }

  @override
  String everyDateInScheduleIsFree(String at) {
    return 'इस शेड्यूल की हर तारीख$at खाली है।';
  }

  @override
  String thisSlotIsAlreadyTaken(String at) {
    return 'यह स्लॉट$at पहले से बुक है। कृपया दूसरी तारीख या समय चुनें।';
  }

  @override
  String slotTakenOnEveryScheduleDate(String at) {
    return 'शेड्यूल की हर तारीख पर यह स्लॉट$at बुक है। कृपया दूसरी तारीख या समय चुनें।';
  }

  @override
  String sessionLabelIs(String label) {
    return '$label';
  }

  @override
  String datesCountAre(int count) {
    return '$count तारीखें';
  }

  @override
  String get theOtherSession => 'दूसरा सेशन';

  @override
  String theOtherSessions(int count) {
    return 'बाकी $count सेशन';
  }

  @override
  String get pronounIt => 'इसे';

  @override
  String get pronounThem => 'इन्हें';

  @override
  String alreadyTakenSkipAndBook(
    String which,
    String at,
    String them,
    String rest,
  ) {
    return '$which$at पहले से बुक है। $them छोड़कर $rest बुक करें, या दूसरी तारीख या समय चुनें।';
  }

  @override
  String unavailableWithCount(int count) {
    return 'उपलब्ध नहीं · $count';
  }

  @override
  String availableWithCount(int count) {
    return 'उपलब्ध · $count';
  }

  @override
  String plusMore(String label) {
    return '+ $label';
  }

  @override
  String get moreAvailableDateNoun => 'और उपलब्ध तारीख';

  @override
  String get pickAnotherDate => 'दूसरी तारीख चुनें';

  @override
  String skipAndBook(int count) {
    return 'छोड़ें और $count बुक करें';
  }

  @override
  String get oneDateIsUnavailable => '1 तारीख उपलब्ध नहीं है';

  @override
  String datesAreUnavailable(int count) {
    return '$count तारीखें उपलब्ध नहीं हैं';
  }

  @override
  String get continueWithoutTheseDates =>
      'इन तारीखों के बिना जारी रखें, या दूसरी तारीख और स्लॉट चुनें।';

  @override
  String get continueWithOneDate => '1 तारीख के साथ जारी रखें';

  @override
  String continueWithDates(int count) {
    return '$count तारीखों के साथ आगे बढ़ें';
  }

  @override
  String get chooseAnotherDateAndSlot => 'दूसरी तारीख और स्लॉट चुनें';

  @override
  String get noLocationsFoundForThatSearch =>
      'इस खोज के लिए कोई जगह नहीं मिली।';

  @override
  String get unableToSearchLocationsRightNow => 'अभी जगह नहीं खोज पा रहे हैं।';

  @override
  String searchingExactLocationFor(String lat, String lng) {
    return '$lat, $lng की सटीक लोकेशन खोज रहे हैं';
  }

  @override
  String pinnedLocation(String lat, String lng) {
    return 'पिन की गई लोकेशन ($lat, $lng)';
  }

  @override
  String get searchPlaceOrTapMapForExactLocation =>
      'सही लोकेशन लेने के लिए जगह खोजें या मैप पर टैप करें।';

  @override
  String get locatingEllipsis => 'लोकेशन ढूँढ रहे हैं...';

  @override
  String get useLocation => 'लोकेशन इस्तेमाल करें';

  @override
  String get selectedPackage => 'चुना गया पैकेज';

  @override
  String get tapToChoosePackage => 'पैकेज चुनने के लिए टैप करें';

  @override
  String get createShop => 'दुकान बनाएँ';

  @override
  String stepOfTotal(int step, int total) {
    return 'स्टेप $step/$total';
  }

  @override
  String advanceRequiredOnEveryCourt(String percent) {
    return 'हर कोर्ट पर ज़रूरी — बुकिंग कन्फ़र्म होने से पहले कम से कम $percent% लिया जाता है।';
  }

  @override
  String get disabled => 'बंद';

  @override
  String nprAmount(String amount) {
    return 'NPR $amount';
  }

  @override
  String get cityFieldName => 'शहर';

  @override
  String get countryFieldName => 'देश';

  @override
  String get futsalNameFieldName => 'फुटसल का नाम';

  @override
  String get contactPhoneFieldName => 'संपर्क फ़ोन';

  @override
  String get contactEmailFieldName => 'संपर्क ईमेल';

  @override
  String get couldNotLoadMoreVenues => 'और वेन्यू लोड नहीं हो सके।';

  @override
  String get startByAddingYourFirstVenue => 'अपना पहला वेन्यू जोड़कर शुरू करें';

  @override
  String get everythingYouOwnAtAGlance => 'आपका सब कुछ, एक नज़र में';

  @override
  String get live => 'लाइव';

  @override
  String get from => 'से';

  @override
  String get hide => 'छिपाएँ';

  @override
  String get show => 'दिखाएँ';

  @override
  String get courtIsNowInactive => 'कोर्ट अब निष्क्रिय है।';

  @override
  String get courtIsNowActive => 'कोर्ट अब सक्रिय है।';

  @override
  String playersCountLowercase(int count) {
    return '$count खिलाड़ी';
  }

  @override
  String get perHrSuffix => ' /घंटा';

  @override
  String get noAdvance => 'कोई एडवांस नहीं';

  @override
  String get makeInactive => 'निष्क्रिय करें';

  @override
  String get makeActive => 'सक्रिय करें';

  @override
  String get noFutsalVenuesYet => 'अभी तक कोई फुटसल वेन्यू नहीं';

  @override
  String get tryADifferentSearchOrFilter => 'कोई दूसरी खोज या फ़िल्टर आज़माएँ।';

  @override
  String get createYourFirstVenueAndAddCourts =>
      'ऑनलाइन बुकिंग के लिए अपना पहला वेन्यू बनाएँ और कोर्ट जोड़ें।';

  @override
  String get myFutsal => 'मेरा फुटसल';

  @override
  String confirmDeleteCourt(String name) {
    return 'क्या आप वाकई \"$name\" को डिलीट करना चाहते हैं? इसे वापस नहीं बदला जा सकता।';
  }

  @override
  String get showerArea => 'शावर एरिया';

  @override
  String get firstAidDesk => 'फर्स्ट एड डेस्क';

  @override
  String get starterPackagePrice => 'NPR 2,500 / महीना';

  @override
  String get growthPackagePrice => 'NPR 5,500 / महीना';

  @override
  String get elitePackagePrice => 'NPR 9,500 / महीना';

  @override
  String get oneVenueProfile => '1 वेन्यू प्रोफ़ाइल';

  @override
  String get basicListingVisibility => 'बेसिक लिस्टिंग विज़िबिलिटी';

  @override
  String get manualBookingConfirmation => 'मैनुअल बुकिंग कन्फ़र्मेशन';

  @override
  String get priorityListingPlacement => 'प्रायोरिटी लिस्टिंग प्लेसमेंट';

  @override
  String get bookingWorkflowSupport => 'बुकिंग वर्कफ़्लो सपोर्ट';

  @override
  String get basicReportingAccess => 'बेसिक रिपोर्टिंग एक्सेस';

  @override
  String get multiCourtManagement => 'मल्टी-कोर्ट मैनेजमेंट';

  @override
  String get premiumBrandingPlacement => 'प्रीमियम ब्रांडिंग प्लेसमेंट';

  @override
  String get prioritySupportRouting => 'प्रायोरिटी सपोर्ट';

  @override
  String get advancePaymentOptional => 'एडवांस पेमेंट वैकल्पिक';

  @override
  String get cancellationAllowed => 'कैंसिलेशन की अनुमति है';

  @override
  String get cancellationNotAllowed => 'कैंसिलेशन की अनुमति नहीं है';

  @override
  String get refundsSupported => 'रिफ़ंड उपलब्ध';

  @override
  String get refundsNotSupported => 'रिफ़ंड उपलब्ध नहीं';

  @override
  String fieldIsRequired(String field) {
    return '$field ज़रूरी है';
  }

  @override
  String fieldMustBePositiveNumber(String field) {
    return '$field एक पॉज़िटिव संख्या होनी चाहिए';
  }

  @override
  String get useLowercaseLettersNumbersHyphensOnly =>
      'सिर्फ़ छोटे अक्षर, अंक और हाइफ़न इस्तेमाल करें';

  @override
  String get enterAValidEmailAddress => 'मान्य ईमेल पता दर्ज करें';

  @override
  String get enterAValidPhoneNumber => 'मान्य फ़ोन नंबर दर्ज करें';

  @override
  String get establishedYearFieldName => 'स्थापना वर्ष';

  @override
  String get enterAValidFourDigitYear => 'मान्य 4 अंकों का वर्ष दर्ज करें';

  @override
  String yearMustBeBetween1900And(String currentYear) {
    return 'साल 1900 और $currentYear के बीच होना चाहिए';
  }

  @override
  String get enterAValidWebsiteUrl => 'मान्य वेबसाइट URL दर्ज करें';

  @override
  String get basicPriceFieldName => 'बेसिक कीमत';

  @override
  String get enterAValidPriceAmount => 'मान्य कीमत दर्ज करें';

  @override
  String get bookingAdvanceDaysFieldName => 'एडवांस बुकिंग दिन';

  @override
  String get cancellationWindowFieldName => 'कैंसिलेशन की समय-सीमा';

  @override
  String get exactLocationIsRequired => 'सही लोकेशन ज़रूरी है';

  @override
  String get selectExactLocationFromMap => 'मैप से सही लोकेशन चुनें';

  @override
  String get enterAValidUrlHttps => 'मान्य URL दर्ज करें (https://...)';

  @override
  String get houseRulesFieldName => 'हाउस रूल्स';

  @override
  String get selectAtLeastOneAmenityOrFacility => 'कम से कम एक सुविधा चुनें।';

  @override
  String get chooseAPackageToContinue => 'जारी रखने के लिए पैकेज चुनें।';

  @override
  String get couldNotReadTheSelectedFile => 'चुनी गई फ़ाइल पढ़ी नहीं जा सकी।';

  @override
  String get couldNotOpenMapsApplication => 'मैप ऐप नहीं खुल सका।';

  @override
  String get venueHasNotSharedMapCoordinates =>
      'इस वेन्यू ने अभी तक मैप लोकेशन साझा नहीं की है।';

  @override
  String get zoomIn => 'ज़ूम इन';

  @override
  String get zoomOut => 'ज़ूम आउट';

  @override
  String hostingSince(String since) {
    return '$since से होस्ट कर रहे हैं';
  }

  @override
  String seeAllCount(String count) {
    return 'सभी देखें ($count)';
  }

  @override
  String get contactForHours => 'समय के लिए संपर्क करें';

  @override
  String get aboutThisVenue => 'इस वेन्यू के बारे में';

  @override
  String get readLess => 'कम पढ़ें';

  @override
  String get readMore => 'और पढ़ें';

  @override
  String get otherCategory => 'अन्य';

  @override
  String get amenityCategoryFacility => 'सुविधा';

  @override
  String get amenityCategoryLighting => 'लाइटिंग';

  @override
  String get amenityCategoryAccess => 'पहुँच';

  @override
  String get amenityCategoryComfort => 'आराम';

  @override
  String get amenityCategoryFood => 'खाना';

  @override
  String get amenityCategorySafety => 'सुरक्षा';

  @override
  String get amenityCategoryConnectivity => 'कनेक्टिविटी';

  @override
  String get couldNotParseFeedbackOptions =>
      'सर्वर से फ़ीडबैक विकल्प पढ़े नहीं जा सके।';

  @override
  String get couldNotParseFeedbackList =>
      'सर्वर से फ़ीडबैक सूची पढ़ी नहीं जा सकी।';

  @override
  String get couldNotParseFeedbackDetails =>
      'सर्वर से फ़ीडबैक विवरण पढ़ा नहीं जा सका।';

  @override
  String get themeLight => 'लाइट';

  @override
  String get themeDark => 'डार्क';

  @override
  String get themeSystem => 'सिस्टम';

  @override
  String get biometricNotAvailableOnDevice =>
      'इस डिवाइस पर Face ID या फ़िंगरप्रिंट उपलब्ध नहीं है।';

  @override
  String get addReasonForDeletingAccount =>
      'कृपया अपना अकाउंट डिलीट करने का कारण बताएँ।';

  @override
  String get myFeedback => 'मेरा फ़ीडबैक';

  @override
  String feedbackSubmissionsSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सबमिशन · विवरण और स्टेटस देखने के लिए किसी एक पर टैप करें',
      one: '$count सबमिशन · विवरण और स्टेटस देखने के लिए किसी एक पर टैप करें',
    );
    return '$_temp0';
  }

  @override
  String get noFeedbackYet => 'अभी तक कोई फ़ीडबैक नहीं';

  @override
  String get submittedFeedbackWillAppearHere =>
      'आपका भेजा गया फ़ीडबैक यहाँ दिखेगा।';

  @override
  String get chooseFeedbackTypeAndCategoryFirst =>
      'कृपया पहले फ़ीडबैक का प्रकार और श्रेणी चुनें।';

  @override
  String get rateYourExperienceBeforeSubmitting =>
      'कृपया भेजने से पहले अपने अनुभव को रेटिंग दें।';

  @override
  String get howWasYourExperience => 'आपका अनुभव कैसा रहा?';

  @override
  String get feedbackMessageHint =>
      'क्या अच्छा लगा? हमें क्या सुधारना चाहिए? जितना ज़्यादा विवरण, उतना बेहतर।';

  @override
  String get addAShortMessage => 'कृपया एक छोटा संदेश लिखें।';

  @override
  String get provideALittleMoreDetail => 'कृपया थोड़ा और विवरण दें।';

  @override
  String get phoneNumberOrEmail => 'फ़ोन नंबर या ईमेल';

  @override
  String get enterAValidContact => 'कृपया मान्य संपर्क दर्ज करें।';

  @override
  String get loadingOptions => 'विकल्प लोड हो रहे हैं...';

  @override
  String get noFeedbackCategoriesAvailable =>
      'कोई फ़ीडबैक श्रेणी उपलब्ध नहीं है।';

  @override
  String get noFeedbackTypesAvailable => 'कोई फ़ीडबैक प्रकार उपलब्ध नहीं है।';

  @override
  String get ratingTerrible => 'बहुत खराब';

  @override
  String get thankYou => 'धन्यवाद!';

  @override
  String get loadingVersion => 'वर्ज़न लोड हो रहा है…';

  @override
  String get madeBy => 'बनाया गया';

  @override
  String get ourMission => 'हमारा मिशन';

  @override
  String get whatWeOffer => 'हम क्या देते हैं';

  @override
  String get whyWeBuiltThis => 'हमने इसे क्यों बनाया';

  @override
  String appVersionLabel(String version) {
    return 'Hamro Futsal · v$version';
  }

  @override
  String versionLabel(String version) {
    return 'v$version';
  }

  @override
  String get feedbackDetailsCouldNotBeOpened => 'फ़ीडबैक विवरण नहीं खुल सका।';

  @override
  String get feedbackDetails => 'फ़ीडबैक विवरण';

  @override
  String get submittedOn => 'भेजने की तारीख';

  @override
  String get contactInfo => 'संपर्क जानकारी';

  @override
  String get loggingOut => 'लॉग आउट हो रहा है…';

  @override
  String get logOut => 'लॉग आउट';

  @override
  String get loading => 'लोड हो रहा है…';

  @override
  String get profileUnavailable => 'प्रोफ़ाइल उपलब्ध नहीं है';

  @override
  String get pullToRefreshYourAccount =>
      'अकाउंट रिफ़्रेश करने के लिए नीचे खींचें';

  @override
  String get logOutQuestion => 'लॉग आउट करें?';

  @override
  String get logOutConfirmationMessage =>
      'अपनी बुकिंग, चैट और प्रोफ़ाइल देखने के लिए आपको फिर से साइन इन करना होगा।';

  @override
  String get vendorAccountActive => 'वेंडर अकाउंट सक्रिय';

  @override
  String get businessVerifiedReadyForBookings =>
      'आपका बिज़नेस वेरिफ़ाई हो चुका है और बुकिंग लेने के लिए तैयार है।';

  @override
  String get vendorActiveVerificationPending =>
      'आपका वेंडर अकाउंट सक्रिय है। बिज़नेस वेरिफ़िकेशन बाकी है।';

  @override
  String get businessUnderReview => 'बिज़नेस की समीक्षा जारी है';

  @override
  String get hamroFutsalReviewingBusinessInfo =>
      'Hamro Futsal आपकी भेजी गई बिज़नेस जानकारी की समीक्षा कर रहा है।';

  @override
  String get businessVerificationRejected => 'बिज़नेस वेरिफ़िकेशन अस्वीकृत';

  @override
  String get reviewBusinessInfoAndResubmit =>
      'अपनी बिज़नेस जानकारी जाँचें और फिर से भेजें।';

  @override
  String get vendorAccountSuspended => 'वेंडर अकाउंट निलंबित';

  @override
  String get contactSupportForAssistance =>
      'मदद के लिए Hamro Futsal सपोर्ट से संपर्क करें।';

  @override
  String get actionRequired => 'कार्रवाई ज़रूरी';

  @override
  String get updateVendorInfoToContinue =>
      'जारी रखने के लिए अपनी वेंडर जानकारी अपडेट करें।';

  @override
  String get completeVendorSetup => 'वेंडर सेटअप पूरा करें';

  @override
  String get finishVenueAndBusinessDetails =>
      'बुकिंग लेना शुरू करने के लिए अपने वेन्यू और बिज़नेस का विवरण पूरा करें।';

  @override
  String get startVendorSetup => 'वेंडर सेटअप शुरू करें';

  @override
  String get addBusinessAndVenueDetails =>
      'वेरिफ़ाइड वेंडर बनने के लिए अपने बिज़नेस और वेन्यू का विवरण जोड़ें।';

  @override
  String get male => 'पुरुष';

  @override
  String get female => 'महिला';

  @override
  String get others => 'अन्य';

  @override
  String get personalInformation => 'व्यक्तिगत जानकारी';

  @override
  String get contactInformation => 'संपर्क जानकारी';

  @override
  String get nameNotProvided => 'नाम नहीं दिया गया';

  @override
  String get addressNotSet => 'पता सेट नहीं है';

  @override
  String get businessName => 'बिज़नेस का नाम';

  @override
  String get enterYourBusinessName => 'अपने बिज़नेस का नाम दर्ज करें';

  @override
  String get enterYourPhoneNumber => 'अपना फ़ोन नंबर दर्ज करें';

  @override
  String get enterYourBusinessAddress => 'अपने बिज़नेस का पता दर्ज करें';

  @override
  String get addAnOptionalMessage => 'संदेश जोड़ें (वैकल्पिक)';

  @override
  String bookingSavedReference(String reference) {
    return 'बुकिंग सेव हो गई। रेफ़रेंस: $reference';
  }

  @override
  String paymentStatusLabel(String payment) {
    return 'पेमेंट: $payment';
  }

  @override
  String referenceLabel(String reference) {
    return 'रेफ़रेंस: $reference';
  }

  @override
  String get receipt => 'रसीद';

  @override
  String get goodDayVendor => 'नमस्ते, वेंडर';

  @override
  String get freeSlots => 'खाली स्लॉट';

  @override
  String get collected => 'वसूला गया';

  @override
  String get due => 'बकाया';

  @override
  String amountInRupees(String amount) {
    return 'Rs. $amount';
  }

  @override
  String dueRsAmount(String amount) {
    return 'बकाया Rs. $amount';
  }

  @override
  String get todaySchedule => 'आज का शेड्यूल';

  @override
  String get tapFreeTimeToAddToBooking =>
      'बुकिंग में जोड़ने के लिए खाली समय पर टैप करें।';

  @override
  String get selectFreeTimesFirst => 'पहले खाली समय चुनें।';

  @override
  String timesSelected(int count) {
    return '$count समय चुना गया';
  }

  @override
  String slotTimeAndPrice(String timeRange, String price) {
    return '$timeRange · Rs. $price';
  }

  @override
  String get customerPhone => 'ग्राहक का फ़ोन';

  @override
  String get totalAmount => 'कुल राशि';

  @override
  String get saveBooking => 'बुकिंग सेव करें';

  @override
  String get todaysBookings => 'आज की बुकिंग';

  @override
  String get searchByNamePhoneOrReference => 'नाम, फ़ोन या रेफ़रेंस से खोजें।';

  @override
  String get searchBooking => 'बुकिंग खोजें';

  @override
  String get noBookingsFound => 'कोई बुकिंग नहीं मिली।';

  @override
  String get tapAFreeTime => 'खाली समय पर टैप करें';

  @override
  String get selectedTimesWillAppearHere => 'चुने गए समय यहाँ दिखेंगे।';

  @override
  String get expenseCategoryRent => 'किराया';

  @override
  String get expenseCategoryMaintenance => 'मेंटेनेंस';

  @override
  String get expenseCategorySalaries => 'वेतन';

  @override
  String get expenseCategorySupplies => 'सामान';

  @override
  String get expenseCategoryMarketing => 'मार्केटिंग';

  @override
  String get expenseCategoryRefreshments => 'जलपान';

  @override
  String get expenseCategoryInsurance => 'बीमा';

  @override
  String get expenseCategoryUtilities => 'बिजली-पानी';

  @override
  String get expenseCategoryOther => 'अन्य';

  @override
  String get paymentMethodCash => 'कैश';

  @override
  String get hourlySpend => 'प्रति घंटा खर्च';

  @override
  String get monthlySpend => 'मासिक खर्च';

  @override
  String get dailySpend => 'दैनिक खर्च';

  @override
  String get monthJan => 'जन';

  @override
  String get monthFeb => 'फ़र';

  @override
  String get monthMar => 'मार्च';

  @override
  String get monthApr => 'अप्रै';

  @override
  String get monthMay => 'मई';

  @override
  String get monthJun => 'जून';

  @override
  String get monthJul => 'जुला';

  @override
  String get monthAug => 'अग';

  @override
  String get monthSep => 'सित';

  @override
  String get monthOct => 'अक्टू';

  @override
  String get monthNov => 'नव';

  @override
  String get monthDec => 'दिस';

  @override
  String get couldNotLoadExpenses => 'खर्च लोड नहीं हो सके।';

  @override
  String expenseAdded(String amount) {
    return 'खर्च जोड़ा गया · $amount';
  }

  @override
  String expenseDeleted(String amount) {
    return 'खर्च डिलीट किया गया · $amount';
  }

  @override
  String expenseUpdated(String amount) {
    return 'खर्च अपडेट किया गया · $amount';
  }

  @override
  String get editExpense => 'खर्च एडिट करें';

  @override
  String get newExpenseTitle => 'नया खर्च';

  @override
  String get pickACategory => 'श्रेणी चुनें';

  @override
  String get details => 'विवरण';

  @override
  String get updateExpense => 'खर्च अपडेट करें';

  @override
  String get saveExpense => 'खर्च सेव करें';

  @override
  String updateExpenseWithAmount(String amount) {
    return 'खर्च अपडेट करें · $amount';
  }

  @override
  String saveExpenseWithAmount(String amount) {
    return 'खर्च सेव करें · $amount';
  }

  @override
  String todayCommaDate(String date) {
    return 'आज, $date';
  }

  @override
  String fileSizeMb(String size) {
    return '$size MB';
  }

  @override
  String fileSizeKb(String size) {
    return '$size KB';
  }

  @override
  String get totalSpend => 'कुल खर्च';

  @override
  String get trend => 'ट्रेंड';

  @override
  String get byCategory => 'श्रेणी के अनुसार';

  @override
  String get byCourt => 'कोर्ट के अनुसार';

  @override
  String recordsForCategory(String category) {
    return 'रिकॉर्ड · $category';
  }

  @override
  String get selectAStartDate => 'शुरुआती तारीख चुनें';

  @override
  String get sevenDays => '7 दिन';

  @override
  String get thirtyDays => '30 दिन';

  @override
  String avgAmount(String amount) {
    return 'औसत $amount';
  }

  @override
  String plusMoreCount(int count) {
    return '+ $count और';
  }

  @override
  String get enterAmountGreaterThan0 => '0 से ज़्यादा राशि दर्ज करें';

  @override
  String get tapToEnterExpenseAmount =>
      'खर्च की राशि दर्ज करने के लिए टैप करें';

  @override
  String avgPerDayWithEntries(String amount, int entries) {
    String _temp0 = intl.Intl.pluralLogic(
      entries,
      locale: localeName,
      other: '$entries एंट्री',
      one: '$entries एंट्री',
    );
    return '≈ $amount / दिन · $_temp0';
  }

  @override
  String get dailyAverage => 'दैनिक औसत';

  @override
  String avgPerEntry(String amount) {
    return 'औसत $amount / एंट्री';
  }

  @override
  String get noExpensesYet => 'अभी तक कोई खर्च नहीं';

  @override
  String get noMatchingRecords => 'कोई मेल खाता रिकॉर्ड नहीं';

  @override
  String get noRecordsYet => 'अभी तक कोई रिकॉर्ड नहीं';

  @override
  String get tryDifferentPeriodVenueOrCategory =>
      'कोई दूसरी अवधि, वेन्यू या श्रेणी आज़माएँ।';

  @override
  String get expensesYouAddWillShowUpHere => 'आपके जोड़े गए खर्च यहाँ दिखेंगे।';

  @override
  String get clearFilters => 'फ़िल्टर हटाएँ';

  @override
  String get addExpense => 'खर्च जोड़ें';

  @override
  String get todayUpper => 'आज';

  @override
  String get yesterdayUpper => 'कल';

  @override
  String dotEntryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count एंट्री',
      one: '$count एंट्री',
    );
    return '· $_temp0';
  }

  @override
  String rangeEntriesSummary(String label, int count, String total) {
    return '$label · $count एंट्री · $total';
  }

  @override
  String customDays(int days) {
    return 'कस्टम · $days दिन';
  }

  @override
  String get allMethods => 'सभी तरीके';

  @override
  String get venueCourt => 'वेन्यू · कोर्ट';

  @override
  String get method => 'तरीका';

  @override
  String get couldNotDownloadChatMedia => 'चैट मीडिया डाउनलोड नहीं हो सका।';

  @override
  String tooManyRequestsTryAgainInMinutes(int minutes) {
    return 'बहुत ज़्यादा अनुरोध। कृपया $minutes मिनट बाद फिर कोशिश करें।';
  }

  @override
  String get tooManyRequestsTryLater =>
      'बहुत ज़्यादा अनुरोध। कृपया बाद में फिर कोशिश करें।';

  @override
  String get tooManyCodesForThisEmail =>
      'इस ईमेल के लिए बहुत ज़्यादा कोड माँगे गए हैं। कृपया दोबारा माँगने से पहले इंतज़ार करें।';

  @override
  String tryAgainInTime(String time) {
    return '$time में फिर कोशिश करें';
  }

  @override
  String resendCodeInTime(String time) {
    return '$time में कोड दोबारा भेजें';
  }

  @override
  String tooManyRequestsTryAgainIn(int seconds) {
    return 'बहुत ज़्यादा अनुरोध। कृपया $seconds सेकंड बाद फिर कोशिश करें।';
  }

  @override
  String get parseTargetConversations => 'बातचीत';

  @override
  String get parseTargetRegisteredUsers => 'रजिस्टर्ड यूज़र';

  @override
  String get parseTargetConversation => 'बातचीत';

  @override
  String get parseTargetGroupConversation => 'ग्रुप बातचीत';

  @override
  String get parseTargetUserPresence => 'यूज़र की उपस्थिति';

  @override
  String get parseTargetProfile => 'प्रोफ़ाइल';

  @override
  String get parseTargetMessages => 'संदेश';

  @override
  String get parseTargetSentMessage => 'भेजा गया संदेश';

  @override
  String get conversationFilterDirect => 'डायरेक्ट';

  @override
  String get conversationFilterGroups => 'ग्रुप';

  @override
  String get conversationFilterArchived => 'आर्काइव';

  @override
  String get conversation => 'बातचीत';

  @override
  String get noMessagesYetSayHello => 'अभी तक कोई संदेश नहीं — हैलो कहें!';

  @override
  String youPrefixed(String text) {
    return 'आप: $text';
  }

  @override
  String get nowLower => 'अभी';

  @override
  String hoursAgoShort(int hours) {
    return '$hours घंटे पहले';
  }

  @override
  String daysAgoShort(int days) {
    return '$days दिन पहले';
  }

  @override
  String get groupPhotoUpdated => 'ग्रुप फ़ोटो अपडेट हो गई।';

  @override
  String get groupUpdated => 'ग्रुप अपडेट हो गया।';

  @override
  String get youJoinedTheGroup => 'आप ग्रुप में शामिल हो गए।';

  @override
  String get invitationDeclined => 'निमंत्रण अस्वीकार किया गया।';

  @override
  String get youLeftTheGroup => 'आपने ग्रुप छोड़ दिया।';

  @override
  String get memberAdded => 'सदस्य जोड़ा गया।';

  @override
  String membersAdded(int count) {
    return '$count सदस्य जोड़े गए।';
  }

  @override
  String get conversationArchived => 'बातचीत आर्काइव की गई।';

  @override
  String get conversationUnarchived => 'बातचीत अनआर्काइव की गई।';

  @override
  String get conversationMuted => 'बातचीत म्यूट की गई।';

  @override
  String get conversationUnmuted => 'बातचीत अनम्यूट की गई।';

  @override
  String get participantBlocked => 'प्रतिभागी ब्लॉक किया गया।';

  @override
  String get participantUnblocked => 'प्रतिभागी अनब्लॉक किया गया।';

  @override
  String get messageDeletedSuccess => 'संदेश डिलीट किया गया।';

  @override
  String get messageMaxFiles =>
      'एक संदेश में ज़्यादा से ज़्यादा 5 फ़ाइलें हो सकती हैं।';

  @override
  String get locationUnavailableCheckPermission =>
      'लोकेशन उपलब्ध नहीं है। लोकेशन अनुमति और सेवाएँ जाँचें।';

  @override
  String get sharedLocation => 'शेयर की गई लोकेशन';

  @override
  String saveFileNamed(String name) {
    return '$name सेव करें';
  }

  @override
  String get couldNotLoadMessages => 'संदेश लोड नहीं हो सके।';

  @override
  String memberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सदस्य',
      one: '$count सदस्य',
    );
    return '$_temp0';
  }

  @override
  String get checkingPresence => 'उपस्थिति जाँची जा रही है…';

  @override
  String get couldNotLoadUsers => 'यूज़र लोड नहीं हो सके।';

  @override
  String get selectAtLeastOneMember => 'कम से कम एक सदस्य चुनें।';

  @override
  String groupMaxMembers(int max) {
    return 'एक ग्रुप में ज़्यादा से ज़्यादा $max सदस्य हो सकते हैं।';
  }

  @override
  String tapToAddUpToPeople(int max) {
    return 'ज़्यादा से ज़्यादा $max लोग जोड़ने के लिए टैप करें।';
  }

  @override
  String get noUsersFound => 'कोई यूज़र नहीं मिला';

  @override
  String get registeredUsersWillAppearHere => 'रजिस्टर्ड यूज़र यहाँ दिखेंगे।';

  @override
  String declineInvitationTo(String title) {
    return '\"$title\" का निमंत्रण अस्वीकार करें?';
  }

  @override
  String get couldNotLoadConversations => 'बातचीत लोड नहीं हो सकी।';

  @override
  String get selectAConversation => 'बातचीत चुनें';

  @override
  String get pickAChatToReadAndReply =>
      'पढ़ने और जवाब देने के लिए सूची से चैट चुनें।';

  @override
  String get couldNotLoadMoreConversations => 'और बातचीत लोड नहीं हो सकी।';

  @override
  String conversationsUnreadSummary(int count) {
    return '$count बातचीत';
  }

  @override
  String conversationsUnreadSummarySuffix(int unread) {
    return ' · $unread अपठित';
  }

  @override
  String get creatingEllipsis => 'बना रहे हैं...';

  @override
  String get cannotSendMessagesInConversation =>
      'आप इस बातचीत में संदेश नहीं भेज सकते।';

  @override
  String get typeHere => 'यहाँ लिखें';

  @override
  String get notifyEveryone => 'सभी को सूचित करें';

  @override
  String get deletedMessage => 'डिलीट किया गया संदेश';

  @override
  String replyingTo(String senderName, String body) {
    return '$senderName को जवाब दे रहे हैं: $body';
  }

  @override
  String get replyingToMessageFallback => 'संदेश';

  @override
  String get attachment => 'अटैचमेंट';

  @override
  String get messageDeleted => 'संदेश डिलीट हो गया';

  @override
  String opensInTheApp(String text) {
    return '$text, ऐप में खुलता है';
  }

  @override
  String userNumber(int id) {
    return 'यूज़र #$id';
  }

  @override
  String get selectAtLeastOneNewMember => 'कम से कम एक नया सदस्य चुनें।';

  @override
  String get choosePeopleToAddInGroup =>
      'इस ग्रुप में जोड़ने के लिए लोगों को चुनें';

  @override
  String addMemberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सदस्य जोड़ें',
      one: '$count सदस्य जोड़ें',
    );
    return '$_temp0';
  }

  @override
  String get noMatchingConversations => 'कोई मेल खाती बातचीत नहीं';

  @override
  String get tryDifferentFilterOrSearch =>
      'कोई दूसरा फ़िल्टर या खोज शब्द आज़माएँ।';

  @override
  String get yourConversationsWillAppearHere => 'आपकी बातचीत यहाँ दिखेगी।';

  @override
  String get greetingFallbackName => 'दोस्त';

  @override
  String get checkConnectionAndTryAgain =>
      'कृपया अपना कनेक्शन जांचें और फिर से कोशिश करें।';

  @override
  String get rsPriceUnavailable => 'Rs. --';

  @override
  String rsDotAmount(String amount) {
    return 'Rs. $amount';
  }

  @override
  String distanceKm(String value) {
    return '$value कि.मी.';
  }

  @override
  String get thisMonthRevenue => 'इस महीने की कमाई';

  @override
  String get bookedSlotsThisMonth => 'इस महीने बुक हुए स्लॉट';

  @override
  String get courtUsageToday => 'आज कोर्ट का उपयोग';

  @override
  String get cancelledReservations => 'रद्द की गई बुकिंग';

  @override
  String get openNow => 'अभी खुला है';

  @override
  String get closedNow => 'अभी बंद है';

  @override
  String get merchant => 'मर्चेंट';

  @override
  String get futsalVendor => 'फुटसल वेंडर';

  @override
  String get management => 'मैनेजमेंट';

  @override
  String activeNowAt(String time) {
    return 'अभी सक्रिय · $time';
  }

  @override
  String get markRead => 'पढ़ा हुआ मार्क करें';

  @override
  String get read => 'पढ़ा गया';

  @override
  String get equipment => 'उपकरण';

  @override
  String get history => 'इतिहास';

  @override
  String get football => 'फुटबॉल';

  @override
  String get trainingBibs => 'ट्रेनिंग बिब्स';

  @override
  String get goalkeeperGloves => 'गोलकीपर दस्ताने';

  @override
  String get conesSetOf10 => 'कोन (10 का सेट)';

  @override
  String get shinGuards => 'शिन गार्ड';

  @override
  String get futsalBoots => 'फुटसल जूते';

  @override
  String get waterBottle => 'पानी की बोतल';

  @override
  String get towel => 'तौलिया';

  @override
  String get tacticBoard => 'टैक्टिक बोर्ड';

  @override
  String get bibs => 'बिब्स';

  @override
  String get gloves => 'दस्ताने';

  @override
  String get cones => 'कोन';

  @override
  String get boots => 'जूते';

  @override
  String get bottle => 'बोतल';

  @override
  String get overdue => 'समय सीमा पार';

  @override
  String get returned => 'लौटाया गया';

  @override
  String equipmentAdded(String name) {
    return 'उपकरण जोड़ा गया · $name';
  }

  @override
  String get addEquipmentFirst => 'पहले उपकरण जोड़ें';

  @override
  String rentalStartedFor(String customer) {
    return '$customer के लिए किराया शुरू हुआ';
  }

  @override
  String markedReturned(String customer) {
    return 'वापस किया गया मार्क किया · $customer';
  }

  @override
  String get addItemsToStartRenting =>
      'किराए पर देना शुरू करने के लिए आइटम जोड़ें।';

  @override
  String equipmentRateAndDeposit(
    String kind,
    String hourlyRate,
    String deposit,
  ) {
    return '$kind · $hourlyRate/घंटा · डिपॉज़िट $deposit';
  }

  @override
  String get outOfStock => 'स्टॉक में नहीं';

  @override
  String availableCount(int count) {
    return '$count उपलब्ध';
  }

  @override
  String percentOfStockRented(int percent) {
    return 'स्टॉक का $percent% अभी किराए पर है';
  }

  @override
  String get noActiveRentals => 'कोई सक्रिय रेंटल नहीं';

  @override
  String get noHistoryYet => 'अभी तक कोई इतिहास नहीं';

  @override
  String get startNewRentalFromButtonBelow =>
      'नीचे दिए बटन से नया रेंटल शुरू करें।';

  @override
  String get returnedRentalsWillAppearHere => 'लौटाए गए रेंटल यहां दिखेंगे।';

  @override
  String equipmentWithQty(String name, int qty) {
    return '$name · ×$qty';
  }

  @override
  String get overdueBy => 'इतनी देर से लंबित';

  @override
  String get returnsIn => 'लौटाने में बाकी';

  @override
  String returnedAt(String time) {
    return 'वापस किया · $time';
  }

  @override
  String get itemType => 'आइटम का प्रकार';

  @override
  String get pickAType => 'प्रकार चुनें';

  @override
  String get pickAnItem => 'आइटम चुनें';

  @override
  String nameWithHourlyRate(String name, String hourlyRate) {
    return '$name · $hourlyRate/घंटा';
  }

  @override
  String depositPerUnit(String deposit) {
    return 'डिपॉज़िट $deposit / यूनिट';
  }

  @override
  String get quantityAndDuration => 'मात्रा और अवधि';

  @override
  String onlyUnitsAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'सिर्फ़ $count यूनिट उपलब्ध हैं।',
      one: 'सिर्फ़ $count यूनिट उपलब्ध है।',
    );
    return '$_temp0';
  }

  @override
  String get summary => 'सारांश';

  @override
  String get rate => 'दर';

  @override
  String rateBreakdown(String rate, int qty, int hours) {
    return '$rate × $qty × $hours घंटे';
  }

  @override
  String get receiptImageDoesNotExist => 'रसीद की इमेज मौजूद नहीं है।';

  @override
  String get receiptImageResolutionTooLow =>
      'रसीद की इमेज का रिज़ॉल्यूशन बहुत कम है';

  @override
  String get receiptImageFileTooSmall => 'रसीद की इमेज फ़ाइल बहुत छोटी है';

  @override
  String get receiptImageAppearsBlank => 'रसीद की इमेज खाली लग रही है';

  @override
  String get receiptImageAppearsBlurry =>
      'रसीद की इमेज धुंधली या पढ़ने लायक नहीं है';

  @override
  String get receiptImageQualityNotAcceptable =>
      'रसीद की इमेज की क्वालिटी स्वीकार्य नहीं है';

  @override
  String get receiptTextNotReadable => 'रसीद का टेक्स्ट पढ़ा नहीं जा सकता';

  @override
  String get merchantNameDoesNotMatch => 'मर्चेंट का नाम मेल नहीं खाता';

  @override
  String expectedAmountNotFound(String amount) {
    return 'अपेक्षित राशि $amount नहीं मिली';
  }

  @override
  String get paymentNotMarkedSuccessful =>
      'भुगतान सफल के रूप में मार्क नहीं है';

  @override
  String get successfulPaymentStatusNotFound =>
      'सफल भुगतान का स्टेटस नहीं मिला';

  @override
  String get transactionReferenceIdNotFound =>
      'ट्रांज़ैक्शन/रेफ़रेंस ID नहीं मिली';

  @override
  String get transactionDateNotFound => 'ट्रांज़ैक्शन की तारीख नहीं मिली';

  @override
  String get qrCodeNotFound => 'QR कोड नहीं मिला';

  @override
  String get transactionIdAlreadySubmitted =>
      'यह ट्रांज़ैक्शन ID पहले ही सबमिट हो चुकी है';

  @override
  String receiptValidationScoreBelow(int score) {
    return 'रसीद सत्यापन स्कोर $score% से कम है';
  }

  @override
  String get proofAcceptedPendingVerification =>
      'प्रमाण स्वीकार किया गया। भुगतान का मैनुअल सत्यापन बाकी है।';

  @override
  String unableToProcessPaymentReceipt(String error) {
    return 'पेमेंट रसीद प्रोसेस नहीं हो सकी: $error';
  }

  @override
  String get fullNameRequired => 'पूरा नाम ज़रूरी है';

  @override
  String get fullNameTooLong => 'पूरा नाम 80 अक्षरों से ज़्यादा नहीं हो सकता';

  @override
  String get fullNameLettersOnly =>
      'पूरे नाम में केवल अक्षर और स्पेस हो सकते हैं';

  @override
  String get emailRequired => 'ईमेल ज़रूरी है';

  @override
  String get emailTooLong => 'ईमेल पता बहुत लंबा है';

  @override
  String get enterValidEmailAddress => 'मान्य ईमेल पता दर्ज करें';

  @override
  String get phoneNumberRequired => 'फ़ोन नंबर ज़रूरी है';

  @override
  String get enterValidNepalMobile => 'मान्य नेपाली मोबाइल नंबर दर्ज करें';

  @override
  String get useNepalMobileFormat =>
      '97/98 से शुरू होने वाला मोबाइल नंबर इस्तेमाल करें (+977 वैकल्पिक)';

  @override
  String get chooseVenueAgainToViewSlots =>
      'उपलब्ध स्लॉट देखने के लिए कृपया फिर से वेन्यू चुनें।';

  @override
  String get bookingNoLongerAvailable => 'यह बुकिंग अब उपलब्ध नहीं है।';

  @override
  String get pickYourSlotAgainToContinue =>
      'जारी रखने के लिए कृपया फिर से स्लॉट चुनें।';

  @override
  String get biometricSignInReason =>
      'Hamro Futsal में साइन इन करने के लिए प्रमाणित करें';

  @override
  String get fileIsEmptyAttachAgain =>
      'यह फ़ाइल खाली है। कृपया इसे फिर से अटैच करें।';

  @override
  String get fileCameThroughEmpty =>
      'यह फ़ाइल खाली आई। कृपया इसे फिर से अटैच करें।';

  @override
  String get fileCouldNotBeRead =>
      'यह फ़ाइल पढ़ी नहीं जा सकी। कृपया इसे फिर से अटैच करें।';

  @override
  String get fileNoLongerAvailable =>
      'यह फ़ाइल अब उपलब्ध नहीं है। कृपया इसे फिर से अटैच करें।';

  @override
  String get unsupportedFileTypeAttachSupported =>
      'चुना गया फ़ाइल प्रकार समर्थित नहीं है। कृपया समर्थित फ़ाइल अटैच करें।';

  @override
  String get theSelectedFile => 'चुनी गई फ़ाइल';

  @override
  String uploadAtMostFiles(int count) {
    return 'आप एक बार में ज़्यादा से ज़्यादा $count फ़ाइलें अपलोड कर सकते हैं।';
  }

  @override
  String namedFileIsEmpty(String name) {
    return '$name खाली है। कृपया इसे फिर से अटैच करें।';
  }

  @override
  String namedFileMustBeOrSmaller(String name, String size) {
    return '$name $size या उससे छोटी होनी चाहिए।';
  }

  @override
  String uploadExceedsRequestLimit(String size) {
    return 'अपलोड $size की रिक्वेस्ट सीमा से ज़्यादा है।';
  }

  @override
  String selectedFilesExceedRequestLimit(String size) {
    return 'चुनी गई फ़ाइलें $size की रिक्वेस्ट सीमा से ज़्यादा हैं।';
  }

  @override
  String onlyFileTypesCanBeUploaded(String types) {
    return 'सिर्फ़ $types फ़ाइलें अपलोड की जा सकती हैं।';
  }

  @override
  String fileMustBeOrSmaller(String size) {
    return 'फ़ाइल $size या उससे छोटी होनी चाहिए।';
  }

  @override
  String imageCouldNotBeReducedBelow(String size) {
    return 'इमेज को $size से छोटा नहीं किया जा सका। कृपया छोटी इमेज चुनें।';
  }

  @override
  String imageStillLargerThan(String size) {
    return 'इमेज अभी भी $size से बड़ी है। कृपया छोटी इमेज चुनें।';
  }

  @override
  String get goodMorning => 'सुप्रभात';

  @override
  String get goodAfternoon => 'नमस्कार';

  @override
  String get goodEvening => 'शुभ संध्या';

  @override
  String get englishAdCalendar => 'अंग्रेज़ी (AD)';

  @override
  String get nepaliBsCalendar => 'नेपाली (BS)';

  @override
  String get adShort => 'AD';

  @override
  String get bsShort => 'BS';

  @override
  String get englishLetters => 'अंग्रेज़ी अक्षर';

  @override
  String get nepaliScript => 'नेपाली';

  @override
  String get serverMalformedData =>
      'सर्वर ने गलत फ़ॉर्मेट का डेटा भेजा, कृपया फिर से कोशिश करें।';

  @override
  String get serverErrorRetry =>
      'सर्वर में त्रुटि हुई और आपका अनुरोध पूरा नहीं हो सका, कृपया फिर से कोशिश करें।';

  @override
  String get noInternetConnectionCheckSettings =>
      'इंटरनेट कनेक्शन नहीं है, कृपया नेटवर्क सेटिंग्स जांचें और फिर से कोशिश करें।';

  @override
  String get networkUnreachable =>
      'नेटवर्क तक नहीं पहुंच पा रहे, कृपया नेटवर्क सेटिंग्स जांचें और फिर से कोशिश करें।';

  @override
  String get noContentFound => 'कोई कंटेंट नहीं मिला।';

  @override
  String get fileTooLargeForServer =>
      'चुनी गई फ़ाइल सर्वर के लिए बहुत बड़ी है। छोटी फ़ाइल चुनकर फिर से कोशिश करें।';

  @override
  String get serverCouldNotReadAttachment =>
      'सर्वर अटैचमेंट नहीं पढ़ सका। छोटी फ़ाइल फिर से अटैच करके कोशिश करें।';

  @override
  String get sessionEnded => 'सेशन खत्म हुआ';

  @override
  String get sessionExpiredLogInAgain =>
      'सेशन की अवधि खत्म हो गई। कृपया फिर से लॉग इन करें।';

  @override
  String get uploadSendTimedOut =>
      'अटैचमेंट भेजते समय अपलोड का समय खत्म हो गया। अपना कनेक्शन जांचें और फिर से कोशिश करें।';

  @override
  String get uploadProcessingTimedOut =>
      'सर्वर द्वारा प्रोसेस करते समय अपलोड का समय खत्म हो गया। फिर से कोशिश करने से पहले जांचें कि आपका बदलाव सेव हुआ या नहीं।';

  @override
  String get unexpectedError => 'अनपेक्षित त्रुटि';

  @override
  String get highImportanceNotificationsChannel => 'उच्च महत्व की सूचनाएं';

  @override
  String get highImportanceNotificationsDescription =>
      'Hamro Futsal से महत्वपूर्ण अपडेट।';

  @override
  String get youHaveNewNotification => 'आपके लिए एक नई सूचना है।';

  @override
  String get mapPreviewUnavailable => 'मैप प्रीव्यू उपलब्ध नहीं है';

  @override
  String get couldNotLoadThisPage => 'यह पेज लोड नहीं हो सका।';

  @override
  String get typePrefix => 'नीचे ';

  @override
  String get belowToConfirm => ' टाइप करके पुष्टि करें।';

  @override
  String get belowToContinue => ' टाइप करके जारी रखें।';

  @override
  String get selectBackgroundColor => 'बैकग्राउंड का रंग चुनें';

  @override
  String get selectTextColor => 'टेक्स्ट का रंग चुनें';

  @override
  String pageOfTotal(int page, int total) {
    return '$total में से $page';
  }

  @override
  String get selectVenueFirst => 'पहले वेन्यू चुनें।';

  @override
  String get deleteProductQuestion => 'प्रोडक्ट डिलीट करें?';

  @override
  String removeProductConfirmation(String name) {
    return 'इससे $name आपके प्रोडक्ट्स से हट जाएगा।';
  }

  @override
  String productsCount(String count) {
    return '$count प्रोडक्ट';
  }

  @override
  String get manageProductsSubtitle =>
      'हर वेन्यू के लिए प्रोडक्ट का नाम, कीमत और सक्रिय स्थिति मैनेज करें।';

  @override
  String get selectVenue => 'वेन्यू चुनें';

  @override
  String get productList => 'प्रोडक्ट सूची';

  @override
  String get editProduct => 'प्रोडक्ट एडिट करें';

  @override
  String get deleteProduct => 'प्रोडक्ट डिलीट करें';

  @override
  String get updateProduct => 'प्रोडक्ट अपडेट करें';

  @override
  String get createProduct => 'प्रोडक्ट बनाएं';

  @override
  String get productName => 'प्रोडक्ट का नाम';

  @override
  String get productNameHint => 'पानी की बोतल';

  @override
  String get enterProductName => 'प्रोडक्ट का नाम दर्ज करें';

  @override
  String get enterValidPrice => 'मान्य कीमत दर्ज करें';

  @override
  String get activeProduct => 'सक्रिय प्रोडक्ट';

  @override
  String get visibleForSale => 'बिक्री के लिए दिख रहा है';

  @override
  String get hiddenFromSale => 'बिक्री से छिपा हुआ';

  @override
  String get noProductsYet => 'अभी तक कोई प्रोडक्ट नहीं';

  @override
  String get tapCreateToAddFirstProduct =>
      'अपना पहला प्रोडक्ट जोड़ने के लिए \'बनाएं\' पर टैप करें।';

  @override
  String get selectVenueToManageProducts =>
      'प्रोडक्ट मैनेज करने के लिए वेन्यू चुनें';

  @override
  String itemsYouSellAt(String venueName) {
    return '$venueName पर आपके बेचे जाने वाले सामान';
  }

  @override
  String get newProduct => 'नया प्रोडक्ट';

  @override
  String get totalProducts => 'कुल प्रोडक्ट';

  @override
  String get averagePrice => 'औसत कीमत';

  @override
  String get searchProducts => 'प्रोडक्ट खोजें';

  @override
  String get noProductsMatchSearch =>
      'आपकी खोज से मेल खाता कोई प्रोडक्ट नहीं है।';

  @override
  String get actionsUpper => 'कार्रवाई';

  @override
  String get noVenuesFoundForProducts =>
      'प्रोडक्ट के लिए कोई वेन्यू नहीं मिला।';

  @override
  String get productCreatedSuccessfully => 'प्रोडक्ट सफलतापूर्वक बनाया गया।';

  @override
  String get productUpdatedSuccessfully =>
      'प्रोडक्ट सफलतापूर्वक अपडेट किया गया।';

  @override
  String get productDeletedSuccessfully =>
      'प्रोडक्ट सफलतापूर्वक डिलीट किया गया।';

  @override
  String get couldNotReadVenuesFromServer =>
      'सर्वर से वेन्यू नहीं पढ़े जा सके।';

  @override
  String get couldNotReadProductsFromServer =>
      'सर्वर से प्रोडक्ट नहीं पढ़े जा सके।';

  @override
  String get venueVendor => 'वेन्यू वेंडर';

  @override
  String get yourEmail => 'आपका ईमेल';

  @override
  String get otpResentSuccessfullyCheckEmail =>
      'OTP सफलतापूर्वक दोबारा भेजा गया। अपना ईमेल देखें।';

  @override
  String get otpVerifiedSuccessfully => 'OTP सफलतापूर्वक सत्यापित हुआ।';

  @override
  String get otpVerifiedSuccessfullyShort => 'OTP सफलतापूर्वक सत्यापित हुआ';

  @override
  String get otpVerifiedPleaseSignIn =>
      'OTP सफलतापूर्वक सत्यापित हुआ। जारी रखने के लिए कृपया साइन इन करें।';

  @override
  String enterOtpCodeSentTo(int otpLength, String email) {
    return '$email पर भेजा गया $otpLength अंकों का कोड दर्ज करें';
  }

  @override
  String enterOtpCodeAndChooseNewPassword(int otpLength, String email) {
    return '$email पर भेजा गया $otpLength अंकों का कोड दर्ज करें और नया पासवर्ड चुनें';
  }

  @override
  String chooseNewPasswordFor(String email) {
    return '$email के लिए नया पासवर्ड चुनें';
  }

  @override
  String get verifyOtp => 'OTP सत्यापित करें';

  @override
  String resendCodeIn(int seconds) {
    return '${seconds}s में कोड दोबारा भेजें';
  }

  @override
  String get sendOtp => 'OTP भेजें';

  @override
  String get noBiometricAccountSaved =>
      'कोई बायोमेट्रिक अकाउंट सेव नहीं है। पहले अपने पासवर्ड से साइन इन करें।';

  @override
  String get emailIsRequired => 'ईमेल ज़रूरी है';

  @override
  String get pleaseConfirmYourPassword => 'कृपया अपने पासवर्ड की पुष्टि करें';

  @override
  String get welcomeBack => 'फिर से स्वागत है';

  @override
  String get createYourAccount => 'अपना अकाउंट बनाएं';

  @override
  String get signInToBookMatchesOrManageVenue =>
      'मैच बुक करने या अपना वेन्यू मैनेज करने के लिए साइन इन करें।';

  @override
  String get joinAsPlayerOrVenueVendor =>
      'खिलाड़ी या वेन्यू वेंडर के रूप में जुड़ें।';

  @override
  String get signInTitle => 'साइन इन';

  @override
  String get createAccountTitle => 'अकाउंट बनाएं';

  @override
  String get newToHamroFutsal => 'Hamro Futsal पर नए हैं?';

  @override
  String get alreadyHaveAnAccount => 'पहले से अकाउंट है?';

  @override
  String get createAccount => 'अकाउंट बनाएं';

  @override
  String get signIn => 'साइन इन';

  @override
  String get termsAndConditions => 'नियम और शर्तें';

  @override
  String get privacyPolicy => 'गोपनीयता नीति';

  @override
  String get signInWithBiometrics => 'बायोमेट्रिक से साइन इन करें';

  @override
  String get loginSuccessful => 'लॉग इन सफल रहा';

  @override
  String get googleSignInNotConfigured =>
      'इस ऐप वर्ज़न के लिए Google साइन-इन कॉन्फ़िगर नहीं है। कृपया सपोर्ट से संपर्क करें। (Google 10)';

  @override
  String googleErrorCode(String code) {
    return '(Google $code)';
  }

  @override
  String get registrationSuccessful => 'रजिस्ट्रेशन सफल रहा';

  @override
  String get pleaseSelectAccountType => 'कृपया अकाउंट का प्रकार चुनें';

  @override
  String get youMustAcceptTermsToContinue =>
      'जारी रखने के लिए आपको शर्तें स्वीकार करनी होंगी';

  @override
  String get iAgreeToThe => 'मैं इनसे सहमत हूं: ';

  @override
  String get terms => 'शर्तें';

  @override
  String get andConnector => ' और ';

  @override
  String stepLabel(int step) {
    return 'चरण $step';
  }

  @override
  String percentOff(String percent) {
    return '$percent% की छूट';
  }

  @override
  String amountOff(String amount) {
    return '$amount की छूट';
  }

  @override
  String rsAmountOff(String amount) {
    return 'Rs $amount की छूट';
  }

  @override
  String get pointsEarnedTitle => 'कमाए गए पॉइंट';

  @override
  String get pointsRedeemedTitle => 'रिडीम किए गए पॉइंट';

  @override
  String get pointsExpiredTitle => 'एक्सपायर हुए पॉइंट';

  @override
  String get pointsAdjustedTitle => 'एडजस्ट किए गए पॉइंट';

  @override
  String get thatsAllYourRewardActivity => 'आपकी रिवॉर्ड गतिविधि बस इतनी ही है';

  @override
  String get pointsUsed => 'इस्तेमाल हुए पॉइंट';

  @override
  String get pointsLeft => 'बचे हुए पॉइंट';

  @override
  String get validTill => 'मान्य तिथि तक';

  @override
  String worthAmount(String amount) {
    return ' ($amount मूल्य का)';
  }

  @override
  String youCanRedeemPointsForCoupon(String points, String worth) {
    return 'आप $points पॉइंट रिडीम करके कूपन$worth ले सकते हैं।';
  }

  @override
  String morePointsForNextCoupon(String points) {
    return 'अगले कूपन के लिए $points पॉइंट और चाहिए।';
  }

  @override
  String get couponUnlocked => 'कूपन अनलॉक हुआ';

  @override
  String get nextCoupon => 'अगला कूपन';

  @override
  String pointsProgress(String current, String target) {
    return '$current / $target पॉइंट';
  }

  @override
  String get couponsAvailable => 'उपलब्ध कूपन';

  @override
  String couponWithCode(String code) {
    return 'कूपन $code';
  }

  @override
  String refWithValue(String reference) {
    return 'रेफ़ $reference';
  }

  @override
  String balanceWithPoints(String points) {
    return 'बैलेंस $points';
  }

  @override
  String pointsEqualsCoupon(String points, String amount) {
    return '$points पॉइंट = $amount का कूपन।';
  }

  @override
  String pointsEqualsDiscountCoupon(String points) {
    return '$points पॉइंट = 1 डिस्काउंट कूपन।';
  }

  @override
  String get applyCouponAtCheckout =>
      'छूट का इस्तेमाल करने के लिए चेकआउट पर बना हुआ कूपन कोड लगाएं।';

  @override
  String get enterACouponCode => 'कूपन कोड दर्ज करें।';

  @override
  String get emptyAppStoreLookupResponse => 'App Store लुकअप से खाली जवाब मिला';

  @override
  String get appStoreLookupFailed => 'App Store लुकअप विफल रहा';

  @override
  String get noInternetConnection => 'इंटरनेट कनेक्शन नहीं है';

  @override
  String get passwordUpdatedSuccessfully => 'पासवर्ड सफलतापूर्वक अपडेट हुआ।';

  @override
  String get couldNotChangePassword => 'पासवर्ड बदला नहीं जा सका।';

  @override
  String get morningTimeRange => '06:00 AM - 12:00 PM';

  @override
  String get afternoonTimeRange => '12:00 PM - 06:00 PM';

  @override
  String get eveningTimeRange => '06:00 PM - 12:00 AM';

  @override
  String get setYourHourlyBudget => 'अपना प्रति घंटा बजट तय करें';

  @override
  String get minimum => 'न्यूनतम';

  @override
  String get maximum => 'अधिकतम';

  @override
  String get courtPreferences => 'कोर्ट की पसंद';

  @override
  String get chooseCourtAndMatchYouPrefer => 'अपनी पसंद का कोर्ट और मैच चुनें';

  @override
  String get onlyShowCourtsWithPreferredRating =>
      'केवल पसंदीदा रेटिंग वाले कोर्ट दिखाएं';

  @override
  String get anyRating => 'कोई भी रेटिंग';

  @override
  String ratingAndUp(String rating) {
    return '$rating और ऊपर';
  }

  @override
  String get tapStarToSetMinimumRating =>
      'वेन्यू की न्यूनतम रेटिंग तय करने के लिए स्टार पर टैप करें।';

  @override
  String get selectConvenientPlayTimes =>
      'खेलने के लिए एक या अधिक सुविधाजनक समय चुनें';

  @override
  String get yourPreferencesAreReady => 'आपकी पसंद तैयार है';

  @override
  String get refineYourSearch => 'अपनी खोज को बेहतर बनाएं';

  @override
  String get adjustSelectionsToSeeMatchingCourts =>
      'मेल खाते कोर्ट देखने के लिए चयन बदलें या लागू करें।';

  @override
  String get chooseBudgetCourtTypeRatingOrPlayTime =>
      'बजट, कोर्ट का प्रकार, रेटिंग या खेलने का समय चुनें।';

  @override
  String countSelected(String count) {
    return '$count चुने गए';
  }

  @override
  String get couldNotLoadOptions => 'विकल्प लोड नहीं हो सके।';

  @override
  String get showingAllCourts => 'सभी कोर्ट दिखाए जा रहे हैं';

  @override
  String filtersSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count फ़िल्टर चुने गए',
      one: '$count फ़िल्टर चुना गया',
    );
    return '$_temp0';
  }

  @override
  String get showCourts => 'कोर्ट दिखाएं';

  @override
  String get couldNotLoadFaqs => 'FAQ लोड नहीं हो सके।';

  @override
  String get noFaqsYet => 'अभी तक कोई FAQ नहीं';

  @override
  String get faqsWillAppearHere => 'अक्सर पूछे जाने वाले सवाल यहां दिखेंगे।';

  @override
  String get couldNotLoadHelpTopics => 'सहायता विषय लोड नहीं हो सके।';

  @override
  String get noHelpTopicsYet => 'अभी तक कोई सहायता विषय नहीं';

  @override
  String get helpGuidesWillAppearHere =>
      'सहायता और इस्तेमाल करने की गाइड यहां दिखेंगी।';

  @override
  String get connectWithUs => 'हमसे जुड़ें';

  @override
  String get reachOutOnSocialMedia =>
      'सोशल मीडिया पर संपर्क करें — हम आमतौर पर कुछ घंटों में जवाब देते हैं।';

  @override
  String get helpGuides => 'सहायता गाइड';

  @override
  String get helpCenter => 'सहायता केंद्र';

  @override
  String get helpCenterSubtitle =>
      'Hamro Futsal इस्तेमाल करने के लिए जवाब, गाइड और वीडियो।';

  @override
  String get searchFaqsAndGuides => 'FAQ और गाइड खोजें';

  @override
  String noResultsFor(String query) {
    return '\"$query\" के लिए कोई नतीजा नहीं मिला';
  }

  @override
  String get tryDifferentWordOrBrowse =>
      'कोई दूसरा शब्द आज़माएं, या अन्य सेक्शन देखें।';

  @override
  String proofTypesMaxSize(String types, int maxSizeMb) {
    return '$types · अधिकतम $maxSizeMb MB';
  }

  @override
  String get scanAndPay => 'स्कैन करें और भुगतान करें';

  @override
  String get confirmThePayment => 'भुगतान की पुष्टि करें';

  @override
  String get enterWhatYouSentAndAttachReceipt =>
      'आपने जो भेजा वह दर्ज करें और प्रमाण के रूप में रसीद अटैच करें।';

  @override
  String get transactionReference => 'ट्रांज़ैक्शन रेफ़रेंस';

  @override
  String get transactionReferenceHint =>
      'बैंक / eSewa / Khalti ट्रांज़ैक्शन ID';

  @override
  String get enterPaymentTransactionReference =>
      'भुगतान का ट्रांज़ैक्शन रेफ़रेंस दर्ज करें।';

  @override
  String get noteOptional => 'नोट (वैकल्पिक)';

  @override
  String get paymentRemark => 'भुगतान टिप्पणी';

  @override
  String get submitting => 'सबमिट हो रहा है…';

  @override
  String get uploadPaymentProof => 'भुगतान का प्रमाण अपलोड करें';

  @override
  String get uploadReceiptBeforeSubmitting =>
      'सबमिट करने से पहले भुगतान की रसीद अपलोड करें।';

  @override
  String get manage => 'मैनेज करें';

  @override
  String get scanAnyQrToPay => 'भुगतान के लिए कोई भी QR स्कैन करें';

  @override
  String get scanToPay => 'भुगतान के लिए स्कैन करें';

  @override
  String get payTo => 'भुगतान पाने वाला';

  @override
  String get chooseAnExistingPhoto => 'मौजूदा फ़ोटो चुनें';

  @override
  String get takeAPhotoNow => 'अभी फ़ोटो लें';

  @override
  String get browseYourDocuments => 'अपने दस्तावेज़ ब्राउज़ करें';

  @override
  String get addAFile => 'फ़ाइल जोड़ें';

  @override
  String get cameraDidNotFinishSavingImage =>
      'कैमरा इमेज सेव नहीं कर पाया। कृपया फिर से फ़ोटो लें।';

  @override
  String get fileCameThroughEmptySelectAgain =>
      'यह फ़ाइल खाली आई। कृपया इसे फिर से चुनें।';

  @override
  String get couldNotOpenThatFile =>
      'यह फ़ाइल खुल नहीं सकी। कृपया फिर से कोशिश करें।';

  @override
  String get mediaLibrarySubtitle =>
      'इस सेक्शन के लिए सेव मीडिया चुनें या नई फ़ाइलें जोड़ें।';

  @override
  String get uploadWithoutUsableMediaReference =>
      'अपलोड पूरा हुआ, लेकिन इस्तेमाल लायक मीडिया रेफ़रेंस नहीं मिला। कृपया फिर से कोशिश करें।';

  @override
  String get uploadAtMostFiveFiles =>
      'आप एक बार में ज़्यादा से ज़्यादा 5 फ़ाइलें अपलोड कर सकते हैं।';

  @override
  String get selectedImageIsEmpty =>
      'चुनी गई इमेज खाली है। कृपया मूल इमेज फिर से चुनें।';

  @override
  String get couldNotSelectImage =>
      'इमेज चुनी नहीं जा सकी। कृपया फिर से कोशिश करें।';

  @override
  String get couldNotOpenCamera =>
      'कैमरा खुल नहीं सका। कृपया फिर से कोशिश करें।';

  @override
  String filesCount(int count) {
    return '$count फ़ाइलें';
  }

  @override
  String uploadFileToMediaLibraryQuoted(String file) {
    return 'क्या आप \"$file\" को मीडिया लाइब्रेरी में अपलोड करना चाहते हैं?';
  }

  @override
  String uploadFilesToMediaLibrary(String files) {
    return 'क्या आप $files को मीडिया लाइब्रेरी में अपलोड करना चाहते हैं?';
  }

  @override
  String get remoteMediaIsReadOnly =>
      'इस लाइब्रेरी में रिमोट मीडिया केवल देखने के लिए है।';

  @override
  String removeItemFromSavedCollection(String name) {
    return 'क्या आप \"$name\" को अपने सेव किए गए कलेक्शन से हटाना चाहते हैं?';
  }

  @override
  String moreSelected(int count) {
    return '+$count और चुने गए';
  }

  @override
  String get chooseFromYourPhotos => 'अपनी फ़ोटो में से चुनें';

  @override
  String get takeANewPhoto => 'नई फ़ोटो लें';

  @override
  String get browseDocuments => 'दस्तावेज़ ब्राउज़ करें';

  @override
  String get mediaUploadedSuccessfully => 'मीडिया सफलतापूर्वक अपलोड हुआ।';

  @override
  String hoursAgoPlural(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours घंटे पहले',
      one: '$hours घंटा पहले',
    );
    return '$_temp0';
  }

  @override
  String daysAgoPlural(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days दिन पहले',
      one: '$days दिन पहले',
    );
    return '$_temp0';
  }

  @override
  String get venuesYouSaveForLater => 'बाद के लिए सेव किए गए वेन्यू';

  @override
  String savedVenuesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सेव किए गए वेन्यू',
      one: '$count सेव किया गया वेन्यू',
    );
    return '$_temp0';
  }

  @override
  String get services => 'सेवाएँ';

  @override
  String get planOneMonth => '1 महीना';

  @override
  String get planSixMonths => '6 महीने';

  @override
  String get planOneYear => '1 साल';

  @override
  String get perVenue => 'प्रति वेन्यू';

  @override
  String pricePerMonth(String amount) {
    return '$amount/महीना';
  }

  @override
  String savePercent(int percent) {
    return '$percent% बचत';
  }

  @override
  String get mostPopular => 'सबसे लोकप्रिय';

  @override
  String get bestValue => 'सबसे फ़ायदेमंद';

  @override
  String get chooseVenuesToPaySubtitle =>
      'चुने हुए वेन्यू के लिए या सभी वेन्यू के लिए एक साथ भुगतान करें।';

  @override
  String get payPerVenue => 'वेन्यू के अनुसार';

  @override
  String get payAllAtOnce => 'सभी एक साथ';

  @override
  String allVenuesIncluded(int count) {
    return 'इस भुगतान में सभी $count वेन्यू शामिल हैं।';
  }

  @override
  String get planExpired => 'प्लान समाप्त';

  @override
  String get amountToPay => 'भुगतान राशि';

  @override
  String planForVenues(String plan, int count) {
    return '$plan × $count वेन्यू';
  }

  @override
  String get sendServicePaymentUsingQr =>
      'इस QR से Hamro Futsal को राशि भेजें।';

  @override
  String get submitServicePayment => 'भुगतान सबमिट करें';

  @override
  String get selectAtLeastOneVenueToPay =>
      'भुगतान के लिए कम से कम एक वेन्यू चुनें।';

  @override
  String get servicePaymentSubmitted =>
      'भुगतान सत्यापन के लिए भेजा गया। स्वीकृत होते ही प्लान शुरू होगा।';

  @override
  String get paymentHistory => 'भुगतान इतिहास';

  @override
  String get noServicePaymentsYet => 'अभी तक कोई भुगतान नहीं';

  @override
  String get servicePaymentsAppearHere =>
      'आपके भुगतान किए गए प्लान यहां दिखेंगे।';

  @override
  String get verified => 'सत्यापित';

  @override
  String paidOnDate(String date) {
    return '$date को भुगतान';
  }

  @override
  String get freeTrial => 'फ़्री ट्रायल';

  @override
  String get planActive => 'प्लान सक्रिय';

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन बाकी',
      one: '1 दिन बाकी',
      zero: 'आज समाप्त',
    );
    return '$_temp0';
  }

  @override
  String endsOnDate(String date) {
    return '$date को समाप्त';
  }

  @override
  String endedOnDate(String date) {
    return '$date को समाप्त हुआ';
  }

  @override
  String venuesCoveredCount(int covered, int total) {
    return '$total में से $covered वेन्यू कवर';
  }

  @override
  String get upgradeYourServicePlan => 'अपना सर्विस प्लान अपग्रेड करें';

  @override
  String get upgradeYourServicePlanSubtitle =>
      'कितने समय के लिए भुगतान करना है चुनें। कीमत प्रति वेन्यू है।';

  @override
  String get whoIsThisPaymentFor => 'यह भुगतान किन वेन्यू के लिए है?';

  @override
  String get continueToPay => 'भुगतान पर जाएं';

  @override
  String paymentsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count भुगतान',
      one: '1 भुगतान',
      zero: 'अभी तक कोई भुगतान नहीं',
    );
    return '$_temp0';
  }

  @override
  String awaitingVerificationCount(int count) {
    return '$count सत्यापन की प्रतीक्षा में';
  }

  @override
  String proofFileTooLarge(int maxSizeMb) {
    return 'फ़ाइल $maxSizeMb MB से बड़ी है। छोटी फ़ाइल चुनें।';
  }

  @override
  String get couldNotReadProofFile =>
      'वह फ़ाइल पढ़ी नहीं जा सकी। दूसरी आज़माएं।';

  @override
  String get paymentPendingForVenues =>
      'इन वेन्यू का एक भुगतान पहले से सत्यापन की प्रतीक्षा में है।';

  @override
  String get venueCoverage => 'वेन्यू कवरेज';

  @override
  String get upgradePlan => 'प्लान अपग्रेड करें';

  @override
  String get payForServices => 'सेवाओं का भुगतान';

  @override
  String get serviceAmountNpr => 'राशि (NPR)';

  @override
  String get fullServiceAmountInOnePayment =>
      'पूरी राशि एक ही भुगतान में दी जाती है।';

  @override
  String get venuesOnTrial => 'ट्रायल पर';

  @override
  String get venueRules => 'वेन्यू के नियम';

  @override
  String get couldNotReadServicesResponse =>
      'सर्वर का जवाब पढ़ा नहीं जा सका। कृपया फिर से प्रयास करें।';

  @override
  String get paymentDetails => 'भुगतान विवरण';

  @override
  String get couldNotLoadServicePayments => 'सेवा भुगतान लोड नहीं हो सके';

  @override
  String get servicePaymentUnderReviewHint =>
      'हम इस भुगतान की जाँच कर रहे हैं। सत्यापित होने पर प्लान शुरू होगा।';

  @override
  String get plan => 'प्लान';

  @override
  String get reviewedOn => 'समीक्षा की तारीख';

  @override
  String get amountDue => 'देय राशि';

  @override
  String get plansCreated => 'बनाए गए प्लान';

  @override
  String get viewReceipt => 'रसीद देखें';

  @override
  String get couldNotLoadReceipt => 'रसीद लोड नहीं हो सकी';

  @override
  String get couldNotLoadServices => 'आपकी सेवाएँ लोड नहीं हो सकीं';

  @override
  String get testAccountNeverBlocked =>
      'टेस्ट अकाउंट: बुकिंग कभी ब्लॉक नहीं होती।';

  @override
  String get venuesUnderReviewSkipped =>
      'समीक्षाधीन भुगतान वाले वेन्यू छोड़ दिए जाते हैं।';

  @override
  String get planScheduled => 'प्लान निर्धारित';

  @override
  String get noPlan => 'कोई प्लान नहीं';

  @override
  String startsOnDate(String date) {
    return '$date से शुरू';
  }

  @override
  String get renewPlan => 'प्लान रिन्यू करें';

  @override
  String get notCovered => 'कवर नहीं';

  @override
  String get noVenuesToCover =>
      'अभी कोई वेन्यू नहीं। प्लान चुनने के लिए वेन्यू जोड़ें।';

  @override
  String get paymentUnderReview => 'भुगतान समीक्षाधीन';

  @override
  String bonusDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count ट्रायल दिन',
      one: '+1 ट्रायल दिन',
    );
    return '$_temp0';
  }

  @override
  String get datesAreEstimates =>
      'तारीखें अनुमानित हैं; भुगतान सत्यापित होने पर पक्की होंगी।';

  @override
  String get noPlansAvailable => 'अभी कोई प्लान उपलब्ध नहीं है।';

  @override
  String get planRenewalNeeded => 'प्लान रिन्यू करना आवश्यक';

  @override
  String get planRenewalNeededMessage =>
      'इस वेन्यू का सेवा प्लान समाप्त हो गया है। बुकिंग लेते रहने के लिए रिन्यू करें।';

  @override
  String get notNow => 'अभी नहीं';

  @override
  String get submitted => 'जमा किया गया';

  @override
  String get coverage => 'कवरेज';

  @override
  String get pricePerVenue => 'प्रति वेन्यू मूल्य';

  @override
  String get referenceCopied => 'संदर्भ कॉपी किया गया';

  @override
  String get copy => 'कॉपी';

  @override
  String get pdfReceipt => 'PDF रसीद';

  @override
  String get endingSoon => 'जल्द समाप्त';

  @override
  String renewalStartsOn(String date) {
    return 'रिन्यूअल $date से शुरू';
  }

  @override
  String get noPlanForVenueYet => 'अभी कोई प्लान नहीं। नीचे एक चुनें।';

  @override
  String get showLess => 'कम दिखाएँ';

  @override
  String showAllCount(int count) {
    return 'सभी दिखाएँ ($count)';
  }

  @override
  String get howItWorks => 'यह कैसे काम करता है';

  @override
  String get opponentHintOpen => 'ये टीमें खेलने के लिए टीम ढूँढ रही हैं।';

  @override
  String get opponentHintMine => 'आपके पोस्ट किए मैच। चुनें किससे खेलना है।';

  @override
  String get opponentHintAsked => 'दूसरी टीम के चुनने का इंतज़ार है।';

  @override
  String get opponentHintConfirmed => 'खेलने के लिए तैयार। चैट के लिए खोलें।';

  @override
  String get opponentHintTeams => 'आपकी टीमें और खिलाड़ी।';

  @override
  String get joinAMatch => 'किसी मैच में खेलें';

  @override
  String get joinMatchStep1 => '“खुले” में से एक मैच चुनें।';

  @override
  String get joinMatchStep2 => 'अपनी टीम चुनें और खेलने के लिए पूछें।';

  @override
  String get joinMatchStep3 => 'वे आपको चुनें तो मैच पक्का और चैट खुल जाती है।';

  @override
  String get postYourOwnMatch => 'अपना मैच पोस्ट करें';

  @override
  String get postMatchStep1 => 'अपनी टीम, कोर्ट और कौन पैसे देगा चुनें।';

  @override
  String get postMatchStep2 => 'टीमें आपसे खेलने के लिए पूछती हैं।';

  @override
  String get postMatchStep3 => 'एक टीम चुनें। मैच पक्का।';

  @override
  String youPayOfTotal(String share, String total) {
    return 'आप $total में से $share देंगे';
  }

  @override
  String loserPaysOfTotal(String amount, String total) {
    return 'हारने वाला $total में से $amount देगा';
  }

  @override
  String get finishAndPost => 'पूरा करके पोस्ट करें';

  @override
  String get whereWillYouPlay => 'आप कहाँ खेलेंगे?';

  @override
  String get useMyBooking => 'मेरी बुकिंग इस्तेमाल करें';

  @override
  String get useMyBookingHint => 'इस ऐप में बुक किया कोर्ट';

  @override
  String get bookedElsewhereHint => 'वेन्यू, समय और फ़ीस लिखें';

  @override
  String get bookACourtNow => 'अभी कोर्ट बुक करें';

  @override
  String get bookACourtNowHint => 'वेन्यू और खाली समय खोजें';

  @override
  String get whoPaysForTheCourt => 'कोर्ट के पैसे कौन देगा?';

  @override
  String get splitEqually => 'बराबर बाँटें';

  @override
  String get splitEquallyHint => 'हर टीम आधा देगी';

  @override
  String get chooseMyShare => 'मेरा हिस्सा चुनें';

  @override
  String get chooseMyShareHint => 'तय करें आपकी टीम कितना देगी';

  @override
  String get loserPaysMore => 'हारने वाला ज़्यादा देगा';

  @override
  String get loserPaysMoreHint => 'मैच का नतीजा तय करेगा';

  @override
  String winAndYouPay(String amount) {
    return 'जीतने पर: $amount। पैसे वेन्यू पर दें।';
  }

  @override
  String get payAtTheVenueNote =>
      'अभी कोई पैसे नहीं। कोर्ट फ़ीस वेन्यू पर देनी है।';

  @override
  String get teamsThatWantToPlay => 'जो टीमें खेलना चाहती हैं';

  @override
  String get chooseThisTeam => 'इस टीम से खेलें';

  @override
  String get seeOpenMatches => 'खुले मैच देखें';

  @override
  String get matchModeTeam => 'टीम';

  @override
  String get matchModeIndividual => 'व्यक्तिगत';

  @override
  String get soloYou => 'आप';

  @override
  String get soloOpenGames => 'खुले मैच';

  @override
  String get soloMyGames => 'मेरे मैच';

  @override
  String get soloHostGame => 'मैच आयोजित करें';

  @override
  String get individualComingSoon => 'जल्द आ रहा है';

  @override
  String get individualComingSoonMessage =>
      'हम इस पर काम कर रहे हैं। जल्द ही आप बिना टीम के, अकेले भी मैच में शामिल हो सकेंगे।';

  @override
  String get playWithTeam => 'टीम के साथ खेलें';

  @override
  String get soloPreviewNote =>
      'नमूना मैचों के साथ पूर्वावलोकन। यहाँ से अभी दूसरे खिलाड़ियों को कुछ नहीं भेजा जाता।';

  @override
  String soloJoinedOf(int joined, int total) {
    return '$total में से $joined शामिल';
  }

  @override
  String soloSpotsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count जगह बाकी',
    );
    return '$_temp0';
  }

  @override
  String get soloFull => 'मैच भर गया है';

  @override
  String get soloFreeToJoin => 'शामिल होना मुफ़्त';

  @override
  String get soloAnyPosition => 'कोई भी पोज़िशन';

  @override
  String soloLookingFor(String positions) {
    return 'चाहिए: $positions';
  }

  @override
  String get soloHosting => 'आयोजक';

  @override
  String get soloJoined => 'शामिल';

  @override
  String get soloJoinGame => 'मैच में शामिल हों';

  @override
  String get soloGroupChat => 'ग्रुप चैट';

  @override
  String get soloOpenGroupChat => 'ग्रुप चैट खोलें';

  @override
  String get soloChatNotReady => 'इस मैच की ग्रुप चैट अभी नहीं खुली है।';

  @override
  String get soloChatLocked =>
      'आयोजक और दूसरे खिलाड़ियों से चैट करने के लिए मैच में शामिल हों।';

  @override
  String get soloChatJoined =>
      'मैच के सभी खिलाड़ियों के साथ जर्सी, मिलने का समय और टीमें तय करें।';

  @override
  String get soloWhereDoYouPlay => 'आप कहाँ खेलना चाहते हैं?';

  @override
  String get soloYouPayAtVenue => 'आप वेन्यू पर देंगे';

  @override
  String get soloYouAreIn => 'आप शामिल हो गए। कोर्ट पर मिलते हैं!';

  @override
  String get soloGameDetails => 'मैच विवरण';

  @override
  String get soloTheGame => 'मैच';

  @override
  String get soloHostedBy => 'आयोजक';

  @override
  String get soloHost => 'आयोजक';

  @override
  String get soloPositionsNeeded => 'ज़रूरी पोज़िशन';

  @override
  String get soloHostPays => 'कुछ नहीं, आयोजक देगा';

  @override
  String get soloFromTheHost => 'आयोजक की ओर से';

  @override
  String get soloPlayers => 'खिलाड़ी';

  @override
  String soloFriendsOfHost(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'आयोजक के $count दोस्त',
    );
    return '$_temp0';
  }

  @override
  String get soloLeaveGame => 'मैच छोड़ें';

  @override
  String get soloLeaveGameMessage =>
      'आपकी जगह किसी और के लिए खुल जाएगी और आप ग्रुप चैट से हट जाएँगे।';

  @override
  String get soloCancelGame => 'मैच रद्द करें';

  @override
  String get soloCancelGameMessage =>
      'शामिल हुए सभी की जगह चली जाएगी। आपकी कोर्ट बुकिंग रद्द नहीं होगी।';

  @override
  String get soloGameNotAvailable => 'यह मैच अब उपलब्ध नहीं है।';

  @override
  String get soloCouldNotLoad => 'मैच लोड नहीं हो सके';

  @override
  String get soloNoOpenGames => 'अभी कोई खुला मैच नहीं';

  @override
  String get soloNoOpenGamesMessage =>
      'एक मैच आयोजित करें और खिलाड़ियों को आने दें।';

  @override
  String get soloNoGamesOfMine => 'आप अभी किसी मैच में नहीं हैं';

  @override
  String get soloNoGamesOfMineMessage =>
      'जिन मैचों में आप शामिल हों या जो आयोजित करें, वे यहाँ दिखेंगे।';

  @override
  String get soloSeeOpenGames => 'खुले मैच देखें';

  @override
  String get soloGameAndPlayers => 'मैच और खिलाड़ी';

  @override
  String get soloPlayersNeeded => 'आपको कितने खिलाड़ी चाहिए?';

  @override
  String soloPlayersNeededHint(int total, int have) {
    return 'कुल $total खेलेंगे। आपको मिलाकर $have पहले से हैं।';
  }

  @override
  String get soloWhichPositions => 'कौन सी पोज़िशन?';

  @override
  String get soloSkillLevel => 'खेल स्तर';

  @override
  String get soloWhoPays => 'कोर्ट का भुगतान कौन करेगा?';

  @override
  String get soloEveryonePays => 'सब बराबर देंगे';

  @override
  String get soloIPay => 'कोर्ट का भुगतान मैं करूँगा';

  @override
  String get soloIPayHint => 'खिलाड़ी मुफ़्त में शामिल होंगे।';

  @override
  String soloSpotsToFill(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count खिलाड़ी चाहिए',
    );
    return '$_temp0';
  }

  @override
  String get soloNoteToPlayers => 'खिलाड़ियों के लिए नोट (वैकल्पिक)';

  @override
  String get soloNoteHint => 'जर्सी का रंग, पार्किंग, खेलने का अंदाज़';

  @override
  String get soloPublishHint =>
      'सभी जगह भरने तक खिलाड़ी शामिल हो सकते हैं। शामिल होने वाले सभी को ग्रुप चैट मिलती है।';

  @override
  String get soloPostGame => 'मैच पोस्ट करें';

  @override
  String get soloPosted => 'आपका मैच पोस्ट हो गया।';

  @override
  String get soloHowJoin1 => 'कोई खुला मैच और अपनी पोज़िशन चुनें।';

  @override
  String get soloHowJoin2 => 'ग्रुप में दूसरे खिलाड़ियों से चैट करें।';

  @override
  String get soloHowJoin3 => 'पहुँचें और वेन्यू पर अपना हिस्सा दें।';

  @override
  String get soloHowHost1 => 'बताएँ कि कितने खिलाड़ी चाहिए।';

  @override
  String get soloHowHost2 => 'अपना बुक किया कोर्ट जोड़ें, या अभी बुक करें।';

  @override
  String get soloHowHost3 => 'पोस्ट करें। भरने तक खिलाड़ी शामिल होते हैं।';

  @override
  String get paymentDue => 'भुगतान बाकी';

  @override
  String freeOfTotal(int free, int total) {
    return '$total में से $free उपलब्ध';
  }

  @override
  String hourSlots(int count) {
    return '$count घंटे के स्लॉट';
  }

  @override
  String hoursLong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count घंटे',
      one: '$count घंटा',
    );
    return '$_temp0';
  }

  @override
  String get slotEnded => 'समाप्त';

  @override
  String get slotNow => 'अभी';

  @override
  String get slotNext => 'अगला';

  @override
  String get bookSlot => 'बुक करें';

  @override
  String get showFewer => 'कम दिखाएं';

  @override
  String get nothingHere => 'इस दिन यहां कुछ नहीं है।';

  @override
  String amountStillDue(String amount) {
    return '$amount बाकी';
  }

  @override
  String get partial => 'आंशिक';

  @override
  String receivedOfTotal(String received, String total) {
    return '$total में से $received मिला';
  }
}
