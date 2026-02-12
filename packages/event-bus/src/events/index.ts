export const EVENTS = {
  USER_CREATED: 'origami.user.created',
  USER_UPDATED: 'origami.user.updated',
  USER_DELETED: 'origami.user.deleted',
  USER_ACTIVATED: 'origami.user.activated',
  AUTH_LOGIN: 'origami.auth.login',
  AUTH_LOGOUT: 'origami.auth.logout',
  AUDIT_LOG: 'origami.audit.log',
} as const;

export type EventType = (typeof EVENTS)[keyof typeof EVENTS];
