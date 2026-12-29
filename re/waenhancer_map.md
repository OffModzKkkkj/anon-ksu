# WaEnhancerX RE map

- pkg: com.waenhancer 2.1.0-beta-2; targets: com.whatsapp, com.whatsapp.w4b
- WhatsApp no aparelho: 2.26.49.97 (264909700)
- entry: com.waenhancer.xposed.MainHook
- busca de alvos: DexKit (StringSearch) por âncoras de log do WhatsApp; cache em files/waex_*.json; fallback DEX scan

## features (74)

### [automation] Presence Toasts — `PresenceToastsHook`
- prefs: toastdeleted
- queries: waex_presence_message_handler_v4
- âncoras: upsertUserReceiptForMessage/INSERT_RECEIPT_USER

### [automation] Tasker Integration — `TaskerIntegrationHook`
- prefs: tasker_integration
- queries: waex_receipt_incoming_msg_method

### [automation] b — `b`
- prefs: toast_viewed_status, toast_viewed_message

### [automation] f — `f`
- prefs: typing_online_toasts

### [conversation] AntiEditMessages — `AntiEditMessagesHook`
- prefs: anti_edit_messages
- queries: waex_original_key_for_edited_message_v1, waex_anti_edit_method_v14, waex_fmessage_class, waex_shared_msg_proc_plaintext

### [conversation] Broadcast Message Icon — `BroadcastTagHook`
- prefs: broadcast_tag
- queries: waex_broadcast_mark

### [conversation] Chat Bubble Colors — `ChatBubbleColorsHook`
- prefs: bubble_colors
- queries: waex_bubble_layer_factories_v2

### [conversation] Chat Limits Bypass — `ChatLimitsBypassHook`
- prefs: unlimited_pinned_chats
- queries: waex_chat_settings_set_pin, waex_pinned_hash_set_getter, waex_multi_selection_limit_info_class, waex_forward_limit_getter, waex_revoke_time_window_check, waex_pinned_premium_upsell_v2, waex_trim_excess_pins_v2, waex_pin_selected_chats_v2, waex_pin_chat_handler_v2, waex_pin_cap_getter_v4
- âncoras: ConversationPinHelper/trimExcessPinnedChats, PinChatHandler/setArchive

### [conversation] Remove Copied Message Stamp — `CopyStampRemovalHook`
- prefs: stamp_copied_message
- queries: waex_copy_messages_v1

### [conversation] CopyStatusText — `CopyStatusTextHook`

### [conversation] Double Tap Reaction — `DoubleTapReactionHook`
- prefs: doubletap2like
- queries: waex_doubletap_fmessage, waex_fmessage_core, waex_reaction_sender_v2

### [conversation] JumpToFirstMessage — `JumpFirstMessageHook`
- prefs: jump_to_first_message

### [conversation] MessageDeviceSource — `MessageDeviceSourceHook`
- prefs: message_device_source
- queries: waex_device_id, waex_deleted_ts, waex_stt_file, waex_shared_msg_proc_plaintext, waex_fmessage_class, waex_device_jid_class

### [conversation] MinorFixes — `MinorFixesHook`

### [conversation] PreserveDeleteForMe — `PreserveDeleteForMeHook`
- queries: waex_delete_for_me_method_v7
- âncoras: databases/wa.db

### [conversation] ReactionSenderResolver — `ReactionSenderResolver`
- âncoras: FMessage/getSenderUserJid/key.id, FMessage/getSenderUserJid

### [conversation] Remove See More — `RemoveSeeMoreHook`
- prefs: removeseemore
- queries: waex_message_text_limits_v1

### [conversation] RevokeDialogClock — `RevokeDialogClock`
- queries: waex_revoke_server_clock_v1, waex_delete_dialog_builder_v1

### [conversation] Seen Trace — `SeenTraceHook`
- prefs: seen_trace
- queries: waex_seen_trace, waex_seen_trace_msg_id, waex_seen_trace_actionmode_cb_v1

### [conversation] StickerConfirmation — `StickerConfirmHook`
- prefs: sticker_confirm_alert

### [conversation] Remove Sticker Outline — `StickerOutlineHook`
- prefs: remove_sticker_white_outline
- queries: waex_sticker_outline_renderer_v1

### [conversation] b — `b`
- queries: waex_msg_id, waex_key_id, waex_msg_text

### [conversation] d — `d`
- queries: waex_broadcast_mark

### [conversation] e — `e`
- âncoras: databases/msgstore.db

### [customization] Channel Recommendations Filter — `ChannelRecommendationsFilterHook`
- prefs: channels_enhancements
- queries: waex_channel_rec_class

### [customization] Chat Filter Display — `ChatFilterDisplayHook`
- âncoras: HeaderFooterRecyclerViewAdapter/addHeaderViewItemIfNeeded, HeaderFooterRecyclerViewAdapter/addFooterViewItemAtPositionIfNeeded

### [customization] Custom DPI — `CustomDpiHook`

### [customization] Custom Timestamp — `CustomTimeHook`
- queries: waex_time_to_seconds_method

### [customization] FilterItemsHook — `FilterItemsHook`
- prefs: custom_filters
- queries: waex_pro_active, waex_filter_layout_listener

### [customization] Floating Bottom Bar — `FloatingBottomBarHook`
- prefs: floating_bottom_bar
- queries: waex_pro_active, waex_home_activity_class, waex_tab_frame_class

### [customization] Hide Home Tabs — `HideHomeTabsHook`

### [customization] Native Floating Navigation — `NativeFloatingNavigationHook`
- prefs: native_floating_navigation, floating_bottom_bar

### [customization] New Settings Style — `NewSettingsStyleHook`
- queries: waex_home_activity_class

### [customization] Online Presence Indicators — `OnlinePresenceIndicatorsHook`
- prefs: dotonline, showonlinetext
- queries: waex_conversation_row_fillers_v6, waex_presence_subscription_sender_v4

### [customization] Props Override — `PropsOverrideHook`
- queries: waex_props_boolean_method, waex_props_integer_method, waex_props_float_method, waex_props_string_method

### [customization] Separate Chats and Groups — `SeparateGroupsHook`
- prefs: separate_groups_tabs

### [customization] Stories & Status Style — `StatusStyleHook`
- prefs: status_style
- queries: waex_status_style_method

### [customization] Custom colors for text status — `TextStatusComposerHook`
- queries: waex_text_status_composer_fragment_v2, waex_text_status_data_class_v3, waex_text_status_data_consumers_v3, waex_text_status_data_constructor_owners_v3, waex_text_status_data_producers_v3

### [homescreen] Chat List Customizations — `ChatListCustomizationsHook`
- prefs: metaai, dotonline, showonlinetext
- queries: waex_conversations_row_class

### [homescreen] Home Header Actions — `HomeScreenHeaderActionsHook`
- prefs: hide_chats, ghostmode, freezelastseen, show_dndmode, restartbutton, open_wae, typearchive
- queries: waex_home_activity_class

### [homescreen] e — `e`
- prefs: ghostmode, freezelastseen, show_dndmode

### [media] CallRecording — `CallRecordingHook`

### [media] Download View Once — `DownloadViewOnceHook`
- queries: waex_view_once_viewer_activity, waex_wa_view_once_media_menu_v1_
- âncoras: Android/media/com.whatsapp/WhatsApp/

### [media] GalleryMediaExporter — `GalleryMediaExporter`
- âncoras: image/jpeg, image/png, image/gif, image/webp, video/quicktime, video/3gpp, video/3gpp2, video/mp4

### [media] Media Preview — `MediaPreviewHook`
- prefs: media_preview
- âncoras: image/webp, image/jpeg, image/png, video/mp4, audio/aac, audio/ogg, audio/wav, AES/CBC/PKCS5Padding

### [media] Media Quality Bypass — `MediaQualityBypassHook`
- queries: waex_process_image_quality_class, waex_image_compress_quality, waex_video_fps_encoder

### [media] Parallel Downloading — `ParallelDownloadingHook`
- queries: waex_tigon_media_download_response_method

### [media] ProfilePhotoDownload — `ProfilePhotoDownloadHook`
- prefs: download_profile
- âncoras: image/jpeg

### [media] Disable Proximity Sensor — `ProximitySensorHook`

### [media] Status Download — `StatusDownloadHook`
- prefs: status_downloader
- queries: waex_status_playback_contact_fragment, waex_status_playback_base_fragment, waex_status_seen_button

### [media] StatusMediaExporter — `StatusMediaExporter`
- âncoras: audio/mp4, video/mp4, video/x-matroska, image/webp, image/png, image/jpeg, image/gif, audio/ogg, audio/mpeg, audio/aac

### [media] Voice Dictation Button — `VoiceDictationHook`
- queries: waex_dictation, waex_dictation_pressed, waex_dictation.m4a

### [media] Voice Note Transcript Button — `VoiceNoteRowTranscriptHook`

### [media] Voice Note Transcription — `VoiceNoteTranscriptionHook`
- prefs: voice_transcription
- queries: waex_voice_note_path

### [media] a — `a`
- queries: waex_voice_note_path

### [privacy] Always Online — `AlwaysOnlineHook`
- queries: waex_always_online_transition_unavailable
- âncoras: presencestatemanager/startTransitionToUnavailable/new-state

### [privacy] AntiDisappearingMessagesHook — `AntiDisappearingMessagesHook`
- prefs: antidisappearing
- queries: waex_ephemeral_insert_content_values

### [privacy] Anti-Revoke — `AntiRevokeHook`
- prefs: anti_revoke, preserve_own_revoke
- queries: waex_original_key_id, waex_original_date, waex_original_color, waex_deleted_ts, waex_native_revoked_model_v2, waex_fmessage_class, waex_message_key_class, waex_status_to_message_mapper_v2, waex_wa_revoke_message_v1, waex_status_key_class_v3, waex_revoke_status_manager_v3, waex_status_playback_fragment_class_v3, waex_status_playback_refresh_subtitle_v2, waex_status_playback_view_class

### [privacy] Anti-View Once — `AntiViewOnceHook`
- queries: waex_wa_view_once_setters_v1

### [privacy] AutoNextStatusHook — `AutoNextStatusHook`
- queries: waex_status_playback_contact_fragment, waex_status_playback_run_next, waex_status_on_playback_finished

### [privacy] Blue on Reply — `BlueOnReplyHook`
- queries: waex_explicit_chat_receipt_grant, waex_manual_chat_attempt, waex_pending_chat_receipt, waex_manual_status_seen, waex_send_read_receipt_job_class, waex_wa_job_manager_start_anchor, waex_blue_on_reply_send_e2e_job

### [privacy] Call Privacy — `CallPrivacyHook`
- prefs: custom_privacy
- queries: waex_voip_on_call_state_changed, waex_calls
- âncoras: voip/callStateChangedOnUIThread

### [privacy] CustomPrivacyHook — `CustomPrivacyHook`
- prefs: custom_privacy
- queries: waex_custom_privacy_tile

### [privacy] Do Not Disturb (DND) Mode — `DndModeHook`
- queries: waex_wa_message_handler_start_v1, waex_wa_incoming_call_push_v1
- âncoras: MessageHandler/start

### [privacy] Freeze Last Seen — `FreezeLastSeenHook`
- queries: waex_presence_set_available
- âncoras: presencestatemanager/setAvailable/new-state

### [privacy] Hide Archived Chats — `HideArchivedChatsHook`
- queries: waex_archive_chat_view_class

### [privacy] Hide Locked Chats — `HideChatsVaultHook`
- prefs: hide_chats

### [privacy] HideForwardedTagHook — `HideForwardedTagHook`
- âncoras: UserActions/userActionForwardMessage, UserActionsMessageForwarding/userActionForwardMessage

### [privacy] Hide Receipts — `HideReceiptsHook`
- queries: waex_protocol_tree_node_class, waex_key_value_class, waex_shared_message_plaintext_v1, waex_send_read_receipt_job_class, waex_send_read_receipt_execution_v2, waex_receipt_node_generator, waex_delivery_anchor_, waex_on_dispatch_message_419, waex_wa_stanza_writer_v1, waex_wa_send_played_receipts_v1
- âncoras: ReadReceipts/sendDeliveryReadReceipt, ReadReceipts/sendDeliveryReceiptIfNotRetry

### [privacy] Locked Chat Notifications — `LockedChatNotificationsHook`
- prefs: locked_chats_message_notifications

### [privacy] Locked Chats Enhancer — `LockedChatsEnhancerHook`
- prefs: locked_chats_enhancer
- queries: waex_contact_picker_data_sinks_v1, waex_locked_chats_notification_query, waex_locked_chats_query_list, waex_chat_cache_class
- âncoras: ContactPickerFragment/onContactsLoaded, ContactPickerFragment/onContactsFilterResult, ContactPickerFragment/onContactsLoadResult

### [privacy] Bypass Screenshot Restriction — `ScreenshotRestrictionBypassHook`

### [privacy] Typing Privacy — `TypingPrivacyHook`
- queries: waex_handle_me_composing_method
- âncoras: HandleMeComposing/sendComposing

### [updates] WhatsAppUpdateSheet — `WhatsAppUpdateSheet`
- queries: waex_prefs

## âncoras dex (38)

- `AES/CBC/PKCS5Padding` ← ./com/waenhancer/xposed/features/media/MediaPreviewHook.smali
- `Android/media/com.whatsapp/WhatsApp/` ← ./com/waenhancer/xposed/features/media/DownloadViewOnceHook.smali
- `Chrome/117.0.5938.150` ← ./com/waenhancer/xposed/features/media/MediaPreviewHook$downloadAndDisplayMedia$$inlined$-addInterceptor$1.smali
- `ContactPickerFragment/onContactsFilterResult` ← ./com/waenhancer/xposed/features/privacy/LockedChatsEnhancerHook.smali
- `ContactPickerFragment/onContactsLoadResult` ← ./com/waenhancer/xposed/features/privacy/LockedChatsEnhancerHook.smali
- `ContactPickerFragment/onContactsLoaded` ← ./com/waenhancer/xposed/features/privacy/LockedChatsEnhancerHook.smali
- `ConversationPinHelper/trimExcessPinnedChats` ← ./com/waenhancer/xposed/features/conversation/ChatLimitsBypassHook.smali
- `FMessage/getSenderUserJid` ← ./com/waenhancer/xposed/features/conversation/ReactionSenderResolver.smali
- `FMessage/getSenderUserJid/key.id` ← ./com/waenhancer/xposed/features/conversation/ReactionSenderResolver.smali
- `HandleMeComposing/sendComposing` ← ./com/waenhancer/xposed/features/privacy/TypingPrivacyHook.smali
- `HeaderFooterRecyclerViewAdapter/addFooterViewItemAtPositionIfNeeded` ← ./com/waenhancer/xposed/features/customization/ChatFilterDisplayHook.smali
- `HeaderFooterRecyclerViewAdapter/addHeaderViewItemIfNeeded` ← ./com/waenhancer/xposed/features/customization/ChatFilterDisplayHook.smali
- `MessageHandler/start` ← ./com/waenhancer/xposed/features/privacy/DndModeHook.smali
- `PinChatHandler/setArchive` ← ./com/waenhancer/xposed/features/conversation/ChatLimitsBypassHook.smali
- `ReadReceipts/sendDeliveryReadReceipt` ← ./com/waenhancer/xposed/features/privacy/HideReceiptsHook.smali
- `ReadReceipts/sendDeliveryReceiptIfNotRetry` ← ./com/waenhancer/xposed/features/privacy/HideReceiptsHook.smali
- `UserActions/userActionForwardMessage` ← ./com/waenhancer/xposed/features/privacy/HideForwardedTagHook.smali
- `UserActionsMessageForwarding/userActionForwardMessage` ← ./com/waenhancer/xposed/features/privacy/HideForwardedTagHook.smali
- `audio/aac` ← ./com/waenhancer/xposed/features/media/MediaPreviewHook.smali
- `audio/mp4` ← ./com/waenhancer/xposed/features/media/StatusMediaExporter.smali
- `audio/mpeg` ← ./com/waenhancer/xposed/features/media/StatusMediaExporter.smali
- `audio/ogg` ← ./com/waenhancer/xposed/features/media/MediaPreviewHook.smali
- `audio/wav` ← ./com/waenhancer/xposed/features/media/MediaPreviewHook.smali
- `databases/msgstore.db` ← ./com/waenhancer/xposed/features/conversation/e.smali
- `databases/wa.db` ← ./com/waenhancer/xposed/features/conversation/PreserveDeleteForMeHook.smali
- `image/gif` ← ./com/waenhancer/xposed/features/media/GalleryMediaExporter.smali
- `image/jpeg` ← ./com/waenhancer/xposed/features/media/GalleryMediaExporter.smali
- `image/png` ← ./com/waenhancer/xposed/features/media/GalleryMediaExporter.smali
- `image/webp` ← ./com/waenhancer/xposed/features/media/GalleryMediaExporter.smali
- `presencestatemanager/setAvailable/new-state` ← ./com/waenhancer/xposed/features/privacy/FreezeLastSeenHook.smali
- `presencestatemanager/startTransitionToUnavailable/new-state` ← ./com/waenhancer/xposed/features/privacy/AlwaysOnlineHook.smali
- `upsertUserReceiptForMessage/INSERT_RECEIPT_USER` ← ./com/waenhancer/xposed/features/automation/PresenceToastsHook.smali
- `video/3gpp` ← ./com/waenhancer/xposed/features/media/GalleryMediaExporter.smali
- `video/3gpp2` ← ./com/waenhancer/xposed/features/media/GalleryMediaExporter.smali
- `video/mp4` ← ./com/waenhancer/xposed/features/media/GalleryMediaExporter.smali
- `video/quicktime` ← ./com/waenhancer/xposed/features/media/GalleryMediaExporter.smali
- `video/x-matroska` ← ./com/waenhancer/xposed/features/media/StatusMediaExporter.smali
- `voip/callStateChangedOnUIThread` ← ./com/waenhancer/xposed/features/privacy/CallPrivacyHook.smali
