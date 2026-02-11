export const EVENTS = {
  USER_CREATED: 'harpia.user.created',
  USER_UPDATED: 'harpia.user.updated',
  USER_DELETED: 'harpia.user.deleted',
  USER_ACTIVATED: 'harpia.user.activated',
  AUTH_LOGIN: 'harpia.auth.login',
  AUTH_LOGOUT: 'harpia.auth.logout',
  AUDIT_LOG: 'harpia.audit.log',
} as const;

export type EventType = (typeof EVENTS)[keyof typeof EVENTS];
