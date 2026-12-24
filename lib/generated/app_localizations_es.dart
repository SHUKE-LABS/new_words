// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get loginScreenTitle => 'Iniciar Sesión / Registrarse';

  @override
  String get emailLabel => 'Correo Electrónico';

  @override
  String get passwordLabel => 'Contraseña';

  @override
  String get loginButton => 'Iniciar Sesión';

  @override
  String get loginSuccessful => 'Inicio de Sesión Exitoso';

  @override
  String get logoutButton => 'Cerrar Sesión';

  @override
  String get invalidCredentials => 'Credenciales inválidas';

  @override
  String get anErrorOccurred => 'Ocurrió un error';

  @override
  String get pleaseEnterEmailAndPassword =>
      'Por favor ingrese correo y contraseña';

  @override
  String get settingsTitle => 'Configuración';

  @override
  String get nativeLanguage => 'Idioma Nativo';

  @override
  String get learningLanguage => 'Idioma a Aprender';

  @override
  String get readAloudVoice => 'Voz de lectura';

  @override
  String get readAloudVoiceAutomatic => 'Automática (la mejor disponible)';

  @override
  String get readAloudVoiceUnavailable =>
      'No hay voces disponibles en este dispositivo';

  @override
  String get readAloudVoiceNeedsConnection => 'Requiere internet';

  @override
  String get ttsVoiceMissingTitle => 'Voz no instalada';

  @override
  String ttsVoiceMissingMessage(String language) {
    return 'No hay instalada una voz de texto a voz utilizable para $language. Abre el instalador de voces para descargar una y vuelve a intentarlo.';
  }

  @override
  String get ttsVoiceInstallButton => 'Instalar voz';

  @override
  String get ttsVoiceQueryFailed =>
      'No se han podido comprobar las voces instaladas. Vuelve a intentarlo.';

  @override
  String ttsVoiceInstallFailed(String language) {
    return 'No se ha podido abrir el instalador de voces. Abre los ajustes de texto a voz del dispositivo, instala una voz de $language y vuelve a intentarlo.';
  }

  @override
  String ttsVoiceIosInstructions(String language) {
    return 'Abre Ajustes > Accesibilidad > Leer y hablar (Contenido leído en sistemas antiguos) > Voces, descarga una voz de $language y vuelve a intentarlo.';
  }

  @override
  String ttsVoiceManualInstructions(String language) {
    return 'Abre los ajustes de texto a voz del dispositivo, instala una voz de $language y vuelve a intentarlo.';
  }

  @override
  String get uiLanguage => 'Idioma de la App';

  @override
  String get themeMode => 'Tema';

  @override
  String get themeModeSystem => 'Sistema';

  @override
  String get themeModeLight => 'Claro';

  @override
  String get themeModeDark => 'Oscuro';

  @override
  String get loading => 'Cargando...';

  @override
  String get notSet => 'No configurado';

  @override
  String get languagesUpdatedSuccessfully =>
      'Idiomas actualizados exitosamente';

  @override
  String get uiLanguageUpdatedSuccessfully =>
      'Idioma de la app actualizado exitosamente';

  @override
  String get loginTitle => 'Iniciar Sesión';

  @override
  String get registerTitle => 'Registrarse';

  @override
  String get confirmPasswordLabel => 'Confirmar Contraseña';

  @override
  String get registerButton => 'Registrarse';

  @override
  String get alreadyHaveAccountLogin => '¿Ya tienes una cuenta? Inicia sesión';

  @override
  String get pleaseSelectLanguage => 'Por favor selecciona un idioma';

  @override
  String get nativeLanguageHint => '¿Qué idioma hablas?';

  @override
  String get learningLanguageHint => '¿Qué idioma quieres aprender?';

  @override
  String get loadingLanguagesAccessibility => 'Cargando idiomas...';

  @override
  String get newWordsTab => 'Nuevas Palabras';

  @override
  String get memoriesTab => 'Memoria';

  @override
  String get storiesTab => 'Historias';

  @override
  String get settingsTab => 'Configuración';

  @override
  String get newWordsTitle => 'Nuevas Palabras';

  @override
  String get memoriesTitle => 'Memoria';

  @override
  String get storiesTitle => 'Historias';

  @override
  String get homeTitle => 'Inicio';

  @override
  String get dailyWordsTitle => 'Palabras Diarias';

  @override
  String get cancelButton => 'Cancelar';

  @override
  String get deleteButton => 'Eliminar';

  @override
  String get saveButton => 'Guardar';

  @override
  String get retryButton => 'Reintentar';

  @override
  String get refreshButton => 'Nueva explicación';

  @override
  String get refreshListButton => 'Actualizar';

  @override
  String get okButton => 'OK';

  @override
  String get confirmButton => 'Confirmar';

  @override
  String get generateButton => 'Generar';

  @override
  String get addWordConfirmButton => 'Agregar';

  @override
  String get lookupWordTitle => 'Explicación de la palabra';

  @override
  String get addToMyWordsButton => 'Agregar a mis palabras';

  @override
  String get addedButton => 'Agregada';

  @override
  String get closeButton => 'Cerrar';

  @override
  String get searchButton => 'Buscar';

  @override
  String get goButton => 'Ir';

  @override
  String get errorPrefix => 'Error:';

  @override
  String get failedToDeleteWord => 'Error al eliminar palabra';

  @override
  String get deleteWordTitle => 'Eliminar Palabra';

  @override
  String get deleteWordConfirmation =>
      '¿Estás seguro de que quieres eliminar esta palabra?';

  @override
  String get noWordsYet =>
      'Aún no hay palabras. ¡Toca + para agregar tu primera palabra!';

  @override
  String wordsDueToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count palabras pendientes hoy',
      one: '1 palabra pendiente hoy',
    );
    return '$_temp0';
  }

  @override
  String get addNewWordTooltip => 'Agregar Nueva Palabra';

  @override
  String get quickAddWordAction => 'Agregar palabra';

  @override
  String get myStoriesTab => 'Mis Historias';

  @override
  String get discoverTab => 'Descubrir';

  @override
  String get favoritesTab => 'Favoritos';

  @override
  String get generateStoriesTooltip => 'Generar Historias';

  @override
  String get noStoriesYet =>
      'Aún no hay historias. ¡Toca + para generar tu primera historia!';

  @override
  String get noDiscoverStories => 'Aún no hay historias para descubrir.';

  @override
  String get noFavoriteStories =>
      'Aún no hay historias favoritas. ¡Toca el ícono del corazón para guardar historias!';

  @override
  String get storyTitle => 'Historia';

  @override
  String get shareStoryTooltip => 'Compartir historia';

  @override
  String get regenerateWithSameWordsTooltip =>
      'Regenerar con las mismas palabras';

  @override
  String get regenerateStoryTitle => 'Regenerar Historia';

  @override
  String get regenerateButton => 'Regenerar';

  @override
  String get storyCopiedToClipboard => '¡Historia copiada al portapapeles!';

  @override
  String get generateStoriesTitle => 'Generar Historias';

  @override
  String get useRecentVocabularyTitle => 'Usar Vocabulario Reciente';

  @override
  String get useRecentVocabularySubtitle =>
      'Generar historias a partir de tus palabras agregadas recientemente';

  @override
  String get customWordsTitle => 'Palabras Personalizadas';

  @override
  String get customWordsSubtitle =>
      'Especifica tus propias palabras para la historia';

  @override
  String get wordsCommaSeparatedLabel => 'Palabras (separadas por comas)';

  @override
  String get wordsHintText => 'aventura, montaña, descubrir';

  @override
  String get generatingText => 'Generando...';

  @override
  String get noMemoriesYet => 'Aún no hay memorias';

  @override
  String get startLearningWords =>
      '¡Comienza a aprender palabras para ver tus memorias de repetición espaciada aquí!';

  @override
  String get failedToLoadMemories => 'Error al cargar memorias';

  @override
  String get failedToLoadWords => 'Error al cargar palabras';

  @override
  String get noWordsFound => 'No se encontraron palabras';

  @override
  String get noWordsOnDate => 'No se aprendieron palabras en esta fecha.';

  @override
  String get generatedByPrefix => 'Generado por:';

  @override
  String get unknownModel => 'Desconocido';

  @override
  String get refreshingText => 'Actualizando...';

  @override
  String get explanationRefreshedSuccessfully =>
      'Explicación actualizada exitosamente';

  @override
  String get defaultExplanationUpdated =>
      'Explicación predeterminada actualizada';

  @override
  String get failedToUpdateDefault => 'Error al actualizar la predeterminada';

  @override
  String get newExplanationGenerated => 'Nueva explicación generada con éxito';

  @override
  String get preferred => 'Preferida';

  @override
  String get setAsPreferred => 'Establecer como preferida';

  @override
  String get resetToAutoDetect => 'Restablecer a Detección Automática';

  @override
  String get languageResetToAutoDetect =>
      'Idioma restablecido a detección automática';

  @override
  String get autoDetection => 'Detección Automática';

  @override
  String get changeLanguagesTitle => 'Cambiar Idiomas';

  @override
  String get chooseLanguagesTitle => 'Elige tus idiomas';

  @override
  String get loadingLanguagesText => 'Cargando idiomas...';

  @override
  String get nativeLanguageLabel => 'Idioma Nativo';

  @override
  String get learningLanguageLabel => 'Idioma a Aprender';

  @override
  String get usingOfflineLanguageList => 'Usando lista de idiomas sin conexión';

  @override
  String get failedToUpdateLanguages => 'Error al actualizar idiomas:';

  @override
  String get gotNewWordTitle => '¿Tienes una nueva palabra?';

  @override
  String get enterWordOrPhrase => 'Ingresa una palabra o frase.';

  @override
  String get tooLongMaxCharacters =>
      'Demasiado largo -- máximo 100 caracteres.';

  @override
  String get needsAtLeastOneLetter => 'Necesita al menos una letra.';

  @override
  String get couldNotAddWord => 'No se pudo agregar la palabra:';

  @override
  String get pleaseEnterEmailOrUsername =>
      'Por favor ingresa tu correo o nombre de usuario';

  @override
  String get pleaseEnterValidEmail => 'Por favor ingresa un correo válido';

  @override
  String get pleaseEnterPassword => 'Por favor ingresa tu contraseña';

  @override
  String get loginFailed =>
      'Error al iniciar sesión. Por favor intenta de nuevo.';

  @override
  String get unexpectedError => 'Ocurrió un error inesperado:';

  @override
  String get couldNotLoadLanguages =>
      'No se pudieron cargar los idiomas. Usando una lista predeterminada.';

  @override
  String get passwordMinLength =>
      'La contraseña debe tener al menos 6 caracteres';

  @override
  String get passwordsDoNotMatch => 'Las contraseñas no coinciden';

  @override
  String get pleaseSelectBothLanguages =>
      'Por favor selecciona tanto el idioma nativo como el de aprendizaje.';

  @override
  String get registrationFailed =>
      'Error en el registro. Por favor intenta de nuevo.';

  @override
  String get errorLoadingStories => 'Error al cargar historias';

  @override
  String get failedToGenerateStories => 'Error al generar historias:';

  @override
  String get pleaseEnterAtLeastOneWord =>
      'Por favor ingresa al menos una palabra';

  @override
  String get regenerateStoryDescription =>
      'Esto generará nuevas historias usando las mismas palabras de vocabulario:';

  @override
  String get regenerateStoryWarning =>
      'Esto puede tomar unos minutos. ¿Continuar?';

  @override
  String get failedToRegenerateStories => 'Error al regenerar historias:';

  @override
  String get deleteAccount => 'Eliminar Cuenta';

  @override
  String get deleteAccountSubtitle =>
      'Eliminar permanentemente tu cuenta y todos los datos';

  @override
  String get deleteAccountWarning =>
      'Esta acción no se puede deshacer. Tu cuenta y todos los datos asociados serán eliminados permanentemente.';

  @override
  String get deleteAccountDataList => 'Los siguientes datos serán eliminados:';

  @override
  String get deleteAccountData => 'Información de cuenta (correo, contraseña)';

  @override
  String get deleteSettingsData => 'Configuraciones y preferencias de usuario';

  @override
  String get deleteVocabularyData => 'Tus palabras de vocabulario y progreso';

  @override
  String get deleteStoriesData => 'Tus historias y favoritos';

  @override
  String get deleteLearningProgressData =>
      'Progreso de aprendizaje y estadísticas';

  @override
  String get deleteAccountFinalWarning =>
      '¡Esta acción es PERMANENTE y no se puede revertir!';

  @override
  String get deleteAccountConfirm => 'Eliminar Cuenta';

  @override
  String get deletingAccount => 'Eliminando cuenta...';

  @override
  String get accountDeletedSuccessfully => 'Cuenta eliminada exitosamente';

  @override
  String get accountDeletionFailed => 'Error al eliminar cuenta';

  @override
  String get deleteAccountPasswordPrompt =>
      'Introduce tu contraseña para confirmar la eliminación.';

  @override
  String get deleteAccountSubscriptionWarning =>
      'Eliminar tu cuenta no cancela una suscripción de App Store o Google Play. Cancélala en la tienda.';

  @override
  String get deleteAccountProfileLoadFailed =>
      'No se pudieron cargar los datos de tu cuenta. Inténtalo de nuevo.';

  @override
  String get privacyPolicy => 'Política de Privacidad';

  @override
  String get privacyPolicySubtitle =>
      'Aprende cómo recopilamos, usamos y protegemos tu información';

  @override
  String get lastUpdated => 'Última Actualización';

  @override
  String get tableOfContents => 'Tabla de Contenidos';

  @override
  String get informationWeCollect => 'Información que Recopilamos';

  @override
  String get howWeUseInformation => 'Cómo Usamos la Información';

  @override
  String get dataStorageAndSecurity => 'Almacenamiento y Seguridad de Datos';

  @override
  String get thirdPartyServices => 'Servicios de Terceros';

  @override
  String get aiContentReports => 'Informes de contenido generado por IA';

  @override
  String get yourRights => 'Tus Derechos';

  @override
  String get contactInformation => 'Información de Contacto';

  @override
  String get policyUpdates => 'Actualizaciones de Política';

  @override
  String get informationWeCollectDescription =>
      'Recopilamos información que nos proporcionas directamente al usar la aplicación de aprendizaje de vocabulario New Words.';

  @override
  String get personalInformation => 'Información Personal';

  @override
  String get emailAddress =>
      'Dirección de correo electrónico (para creación de cuenta y autenticación)';

  @override
  String get passwordEncrypted =>
      'Contraseña (cifrada y almacenada de forma segura)';

  @override
  String get languagePreferences =>
      'Preferencias de idioma nativo y de aprendizaje';

  @override
  String get learningData => 'Datos de Aprendizaje';

  @override
  String get vocabularyWords =>
      'Palabras de vocabulario que agregas para aprender';

  @override
  String get aiGeneratedExplanations =>
      'Explicaciones e historias generadas por IA';

  @override
  String get learningProgress => 'Progreso de aprendizaje y estadísticas';

  @override
  String get storiesAndFavorites => 'Historias y favoritos que creas';

  @override
  String get howWeUseInformationDescription =>
      'Usamos la información que recopilamos para proporcionar, mantener y mejorar nuestro servicio de aprendizaje de vocabulario.';

  @override
  String get provideAppFunctionality =>
      'Proporcionar funcionalidad y características principales de la aplicación';

  @override
  String get generateAIExplanations =>
      'Generar explicaciones de palabras e historias con IA';

  @override
  String get trackLearningProgress =>
      'Rastrear tu progreso de aprendizaje y dominio del vocabulario';

  @override
  String get manageUserAccount =>
      'Gestionar tu cuenta de usuario y autenticación';

  @override
  String get processSubscriptions =>
      'Procesar suscripciones premium a través de Apple App Store';

  @override
  String get dataStorageDescription =>
      'Almacenamos tus datos localmente en tu dispositivo y en nuestros servidores seguros.';

  @override
  String get localStorage => 'Almacenamiento Local (en tu dispositivo)';

  @override
  String get authenticationTokens =>
      'Tokens de autenticación y datos de sesión';

  @override
  String get userPreferences =>
      'Preferencias y configuraciones de interfaz de usuario';

  @override
  String get appSettings =>
      'Configuración de la aplicación y datos sin conexión';

  @override
  String get serverStorage => 'Almacenamiento en Servidor (cifrado y seguro)';

  @override
  String get accountInformation => 'Información de cuenta y perfil de usuario';

  @override
  String get vocabularyAndProgress =>
      'Palabras de vocabulario y progreso de aprendizaje';

  @override
  String get aiGeneratedContent => 'Explicaciones e historias generadas por IA';

  @override
  String get thirdPartyServicesDescription =>
      'Usamos servicios de terceros mínimos para proporcionar la funcionalidad de nuestra aplicación.';

  @override
  String get aiContentReportsDescription =>
      'Cuando eliges Informar sobre contenido generado por IA, la aplicación abre un correo electrónico prellenado en tu aplicación de correo. El borrador incluye el texto generado y cualquier nota opcional que añadas. Después de revisarlo y pulsar Enviar, tu aplicación de correo lo envía desde tu dirección de correo electrónico a newwords.via.stories@gmail.com. Usamos los informes enviados para revisar los resultados de la IA.';

  @override
  String get googlePlayBilling =>
      'Apple App Store: Para procesar suscripciones premium (gestionado por Apple)';

  @override
  String get noAnalyticsTracking =>
      'No usamos servicios de análisis, publicidad o seguimiento que recopilen tu información personal.';

  @override
  String get yourRightsDescription =>
      'Tienes los siguientes derechos con respecto a tus datos personales:';

  @override
  String get accessYourData =>
      'Acceder y ver todos los datos que tenemos sobre ti';

  @override
  String get updateYourInformation =>
      'Actualizar o corregir la información de tu cuenta';

  @override
  String get deleteYourAccount =>
      'Eliminar permanentemente tu cuenta y todos los datos asociados';

  @override
  String get accountDeletionAvailable => 'Eliminación de Cuenta Disponible';

  @override
  String get accountDeletionDescription =>
      'Puedes eliminar permanentemente tu cuenta y todos los datos a través de nuestro proceso de eliminación seguro.';

  @override
  String get contactInformationDescription =>
      'Si tienes preguntas sobre esta Política de Privacidad o nuestras prácticas de datos, contáctanos:';

  @override
  String get policyUpdatesDescription =>
      'Podemos actualizar esta Política de Privacidad de vez en cuando. Notificaremos a los usuarios sobre cualquier cambio material publicando la nueva Política de Privacidad en la aplicación y actualizando la fecha de \"Última Actualización\". El uso continuado de la aplicación después de los cambios constituye la aceptación de la política actualizada.';

  @override
  String get pronounceWord => 'Pronunciar palabra';

  @override
  String get pronounceSentence => 'Pronunciar frase';

  @override
  String get sampleSentences => 'Frases de Ejemplo';

  @override
  String get downloadingUpdate => 'Descargando actualización...';

  @override
  String get downloadComplete => 'Descarga completada';

  @override
  String get updateFailed => 'Error al actualizar';

  @override
  String get failedToDownload => 'No se pudo descargar la actualización';

  @override
  String get failedToInstall => 'No se pudo instalar la actualización';

  @override
  String get storyReadAloud => 'Leer en voz alta';

  @override
  String get storyPausePlayback => 'Pausar';

  @override
  String get storyStopPlayback => 'Detener';

  @override
  String get storyPlaybackSpeed => 'Velocidad de reproducción';

  @override
  String get storyReadAloudUnsupported =>
      'La lectura en voz alta no está disponible en este dispositivo';

  @override
  String get storyReadAloudNoVoices =>
      'No hay ninguna voz de texto a voz instalada en este dispositivo';

  @override
  String get storyReadAloudEmptyStory =>
      'Esta historia no tiene nada que leer en voz alta';

  @override
  String get storyReadAloudLanguageMissing =>
      'No hay ninguna voz instalada para el idioma de esta historia, por lo que podría usarse otra voz';

  @override
  String get listeningTooltip => 'Práctica auditiva';

  @override
  String get listeningDictationPrompt =>
      'Escucha y escribe la oración completa';

  @override
  String get listeningClozePrompt => 'Escucha y escribe la palabra que falta';

  @override
  String get listeningInputHint => '¿Qué has oído?';

  @override
  String get listeningPlay => 'Reproducir';

  @override
  String get listeningReplay => 'Repetir';

  @override
  String get listeningCheck => 'Comprobar';

  @override
  String get listeningShowAnswer => 'Mostrar respuesta';

  @override
  String get listeningRetry => 'Reintentar';

  @override
  String get listeningNext => 'Siguiente';

  @override
  String get listeningFinish => 'Finalizar';

  @override
  String get listeningOutcomePass => 'Correcto';

  @override
  String get listeningOutcomeNearMiss => 'Casi';

  @override
  String get listeningOutcomeFail => 'No del todo';

  @override
  String get listeningAnswerShown => 'Respuesta mostrada';

  @override
  String get listeningReferenceLabel => 'Referencia';

  @override
  String get listeningUserAnswerLabel => 'Tu respuesta';

  @override
  String get listeningEmptySet =>
      'Esta historia no tiene ninguna oración lo bastante larga para practicar';

  @override
  String get listeningUnavailableUnsupported =>
      'La práctica auditiva necesita texto a voz, que no es compatible con este dispositivo';

  @override
  String get listeningUnavailableNoVoices =>
      'No hay ninguna voz de texto a voz instalada, por lo que la práctica auditiva no está disponible';

  @override
  String get listeningUnavailableLanguageMissing =>
      'No hay ninguna voz instalada para el idioma de esta historia, por lo que la práctica auditiva no está disponible';

  @override
  String get listeningSummaryTitle => 'Conjunto completado';

  @override
  String get listeningSummaryScoreLabel => 'Correcto';

  @override
  String get listeningRestart => 'Practicar de nuevo';

  @override
  String get speakingTooltip => 'Práctica oral';

  @override
  String get speakingPrompt => 'Escucha y repite la oración';

  @override
  String get speakingPlay => 'Reproducir';

  @override
  String get speakingReplay => 'Repetir';

  @override
  String get speakingRecord => 'Grabar';

  @override
  String get speakingStop => 'Detener';

  @override
  String get speakingRecording => 'Escuchándote…';

  @override
  String get speakingTranscriptLabel => 'Lo que se ha oído';

  @override
  String get speakingReferenceLabel => 'Oración';

  @override
  String get speakingDiffLabel => 'Lo que dijiste comparado con la oración';

  @override
  String get speakingAccuracyLabel => 'Precisión de palabras';

  @override
  String get speakingWordAccuracyNote =>
      'Evalúa las palabras que dices, no tu pronunciación.';

  @override
  String get speakingRetry => 'Decir de nuevo';

  @override
  String get speakingNext => 'Siguiente';

  @override
  String get speakingFinish => 'Finalizar';

  @override
  String get speakingOutcomePass => 'Bien dicho';

  @override
  String get speakingOutcomeNearMiss => 'Casi';

  @override
  String get speakingOutcomeFail => 'No del todo';

  @override
  String get speakingEmptySet =>
      'Esta historia no tiene ninguna oración lo bastante larga para practicar';

  @override
  String get speakingUnavailablePlatform =>
      'La práctica oral solo está disponible en Android e iOS';

  @override
  String get speakingUnavailableRecognizer =>
      'No hay ningún reconocedor de voz disponible en este dispositivo, por lo que la práctica oral no está disponible';

  @override
  String get speakingUnavailableNoVoice =>
      'No hay ninguna voz de texto a voz disponible para el idioma de esta historia, por lo que no se puede reproducir la oración';

  @override
  String get speakingUnavailableLocale =>
      'El reconocedor de voz de este dispositivo no admite el idioma de esta historia';

  @override
  String get audioPreparationFailed =>
      'Error al preparar el audio. Inténtalo de nuevo.';

  @override
  String get speakingTryAgain => 'Intentar de nuevo';

  @override
  String get speakingPermissionTitle => 'Acceso al micrófono';

  @override
  String get speakingPermissionRationale =>
      'La práctica oral te graba mientras dices la oración, por lo que necesita el micrófono. El reconocimiento lo realiza el reconocedor de voz de la plataforma, que puede enviar el audio al proveedor de la plataforma.';

  @override
  String get speakingPermissionAllow => 'Permitir micrófono';

  @override
  String get speakingPermissionCancel => 'Ahora no';

  @override
  String get speakingPermissionDenied =>
      'La práctica oral necesita acceso al micrófono';

  @override
  String get speakingPermissionPermanentlyDenied =>
      'El acceso al micrófono está desactivado para esta aplicación. Abre los ajustes para permitirlo y vuelve después.';

  @override
  String get speakingOpenSettings => 'Abrir ajustes';

  @override
  String get speakingErrorNoSpeech =>
      'No se ha oído nada. Pulsa Grabar y di la oración un poco más alto.';

  @override
  String get speakingErrorBusy =>
      'El reconocedor de voz está ocupado. Espera un momento e inténtalo de nuevo.';

  @override
  String get speakingErrorNoMic =>
      'El micrófono no está disponible en este momento.';

  @override
  String get speakingErrorNetwork =>
      'El reconocimiento de voz necesita una conexión de red ahora mismo.';

  @override
  String get speakingErrorLanguage =>
      'El reconocedor de voz no puede reconocer el idioma de esta historia.';

  @override
  String get speakingErrorOther =>
      'Error de reconocimiento de voz. Inténtalo de nuevo.';

  @override
  String get speakingSummaryTitle => 'Conjunto completado';

  @override
  String get speakingSummaryScoreLabel => 'Bien dicho';

  @override
  String get speakingRestart => 'Practicar de nuevo';

  @override
  String get practiceModeRead => 'Leer';

  @override
  String get practiceModeListen => 'Escuchar';

  @override
  String get practiceModeSpeak => 'Hablar';

  @override
  String practiceModeChanged(String mode) {
    return 'Modo $mode';
  }

  @override
  String get storyAutoRepeat => 'Repetir cada oración dos veces';

  @override
  String get storyAutoAdvance => 'Continuar con la siguiente oración';

  @override
  String get practiceWordTooltip => 'Practicar esta palabra';

  @override
  String get practiceWordSearching => 'Buscando una historia con esta palabra…';

  @override
  String get practiceWordNoStoryTitle => 'Aún no hay ninguna historia';

  @override
  String practiceWordNoStoryMessage(String word) {
    return 'Ninguna de tus historias usa «$word» todavía. ¿Generar una ahora?';
  }

  @override
  String get practiceWordGenerating => 'Generando una historia…';

  @override
  String get practiceWordGenerateFailed =>
      'No se pudo generar una historia para esta palabra';

  @override
  String get subscriptionTitle => 'Suscripción';

  @override
  String get subscriptionSettingsEntry => 'Suscripción premium';

  @override
  String get subscriptionPremiumPlan => 'Plan premium';

  @override
  String get subscriptionFreePlan => 'Plan gratuito';

  @override
  String get subscriptionUnlimited => 'Vocabulario ilimitado';

  @override
  String subscriptionExpiresOn(String date) {
    return 'Caduca el $date';
  }

  @override
  String subscriptionGrandfatheredWords(int count) {
    return '$count palabras · mejora para obtener vocabulario ilimitado';
  }

  @override
  String subscriptionWordCount(int saved, int cap) {
    return '$saved/$cap palabras';
  }

  @override
  String get subscriptionMonthly => 'mensual';

  @override
  String get subscriptionYearly => 'anual';

  @override
  String get subscribeButton => 'Suscribirse';

  @override
  String get restorePurchases => 'Restaurar compras';

  @override
  String get subscriptionProductsUnavailable =>
      'Los precios de suscripción no están disponibles temporalmente.';

  @override
  String get subscriptionAutoRenewDisclosure =>
      'El pago se carga a tu Apple ID al confirmar. La suscripción se renueva automáticamente salvo que desactives la renovación al menos 24 horas antes del final del periodo actual.';

  @override
  String get subscriptionManageCancellation =>
      'Gestiona o cancela tu suscripción en los ajustes de tu cuenta de Apple ID.';

  @override
  String get termsOfUse => 'Términos de uso';

  @override
  String get subscriptionLinkFailed => 'No se pudo abrir el enlace legal.';

  @override
  String get subscriptionUnavailablePlatform =>
      'Las suscripciones aún no están disponibles en esta plataforma.';

  @override
  String get subscriptionVerificationFailed =>
      'No pudimos verificar esta compra. No se actualizó tu cuenta.';

  @override
  String get subscriptionPurchaseFailed => 'No se pudo completar la compra.';

  @override
  String get subscriptionCancelled => 'Compra cancelada.';

  @override
  String get dontHaveAccountRegister => '¿No tienes una cuenta? Regístrate';

  @override
  String get pleaseEnterEmail => 'Introduce tu correo electrónico';

  @override
  String get pleaseConfirmPassword => 'Confirma tu contraseña';

  @override
  String get emptyLanguageListFallback =>
      'Se recibió una lista de idiomas vacía; se usará la alternativa.';

  @override
  String get registrationSuccessful => '¡Registro correcto! Bienvenido.';

  @override
  String get wordDeletedSuccessfully => 'Palabra eliminada correctamente';

  @override
  String get readStatus => 'Leído';

  @override
  String get unreadStatus => 'No leído';

  @override
  String moreWords(int count) {
    return '+$count palabras más';
  }

  @override
  String storiesGeneratedSuccessfully(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '¡Se generaron $count historias correctamente!',
      one: '¡1 historia generada correctamente!',
    );
    return '$_temp0';
  }

  @override
  String get generateStoriesDescription =>
      'Crea historias de aprendizaje con palabras de vocabulario en tu idioma de aprendizaje.';

  @override
  String get generateStoriesTip =>
      'Consejo: Usa entre 1 y 10 palabras para obtener mejores resultados. Más palabras crearán varias historias.';

  @override
  String get vocabularySharePrefix => 'Vocabulario:';

  @override
  String newStoriesGenerated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '¡Se generaron $count historias nuevas!',
      one: '¡Se generó 1 historia nueva!',
    );
    return '$_temp0';
  }

  @override
  String get addToFavorites => 'Añadir a favoritos';

  @override
  String get removeFromFavorites => 'Quitar de favoritos';

  @override
  String get storyVocabularyWords => 'Palabras de vocabulario';

  @override
  String createdAt(String date) {
    return 'Creado $date';
  }

  @override
  String readAt(String date) {
    return 'Leído $date';
  }

  @override
  String generatedBy(String model) {
    return 'Generado por $model';
  }

  @override
  String wordsLearned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count palabras aprendidas',
      one: '1 palabra aprendida',
    );
    return '$_temp0';
  }

  @override
  String versionLabel(String version) {
    return 'Versión: $version';
  }

  @override
  String get loginRequired => 'Inicio de sesión requerido';

  @override
  String get loginRequiredMessage =>
      'Debes haber iniciado sesión para eliminar tu cuenta. Inicia sesión primero.';

  @override
  String get reportContent => 'Denunciar';

  @override
  String get reportContentTitle => 'Denunciar contenido generado por IA';

  @override
  String get reportContentDescription =>
      'Se abrirá un correo rellenado previamente. Revísalo y pulsa Enviar para enviar la denuncia.';

  @override
  String get reportReasonLabel => 'Motivo';

  @override
  String get reportReasonOffensive => 'Ofensivo';

  @override
  String get reportReasonWrong => 'Incorrecto o engañoso';

  @override
  String get reportReasonOther => 'Otro';

  @override
  String get reportNoteLabel => 'Nota adicional (opcional)';

  @override
  String get reportNoteHint => 'Añade contexto para el equipo';

  @override
  String get reportOpenEmail => 'Abrir correo';

  @override
  String get reportEmailOpened =>
      'Correo de denuncia abierto. Pulsa Enviar para enviarlo.';

  @override
  String get reportEmailFailed =>
      'No se pudo abrir la aplicación de correo. No se envió la denuncia.';

  @override
  String get continueWithGoogle => 'Continuar con Google';

  @override
  String get googleSignInFailed => 'No se pudo iniciar sesión con Google.';

  @override
  String get googleSignInUnavailable =>
      'El inicio de sesión con Google no está disponible en esta versión.';

  @override
  String get googleSignInCanceled =>
      'Se canceló el inicio de sesión con Google.';

  @override
  String get verifyEmail => 'Verificar correo electrónico';

  @override
  String get verifyEmailSubtitle =>
      'Envía un enlace de verificación a tu correo electrónico.';

  @override
  String get verificationEmailSent => 'Correo de verificación enviado.';

  @override
  String get verificationEmailSendFailed =>
      'No se pudo enviar el correo de verificación.';

  @override
  String get signInWithApple => 'Iniciar sesión con Apple';

  @override
  String get appleSignInFailed => 'No se pudo iniciar sesión con Apple.';

  @override
  String get appleSignInUnavailable =>
      'El inicio de sesión con Apple no está disponible en esta versión.';

  @override
  String get appleSignInCanceled => 'Se canceló el inicio de sesión con Apple.';

  @override
  String get websiteLabel => 'Sitio web:';
}
