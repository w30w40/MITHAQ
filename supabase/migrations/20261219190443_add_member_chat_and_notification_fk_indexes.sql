create index if not exists mithaq_chat_blocks_blocked_id_idx
  on public.mithaq_chat_blocks (blocked_id);

create index if not exists mithaq_chat_hidden_messages_message_id_idx
  on public.mithaq_chat_hidden_messages (message_id);

create index if not exists mithaq_chat_message_stars_user_id_idx
  on public.mithaq_chat_message_stars (user_id);

create index if not exists mithaq_chat_preferences_peer_id_idx
  on public.mithaq_chat_preferences (peer_id);

create index if not exists mithaq_managed_ai_conversations_managed_profile_id_idx
  on public.mithaq_managed_ai_conversations (managed_profile_id);

create index if not exists mithaq_managed_ai_messages_sender_user_id_idx
  on public.mithaq_managed_ai_messages (sender_user_id);

create index if not exists mithaq_notifications_actor_id_idx
  on public.mithaq_notifications (actor_id);
