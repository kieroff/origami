export class EnumHelper {
  static getValues<T extends Record<string, unknown>>(
    enumObj: T,
  ): Array<T[keyof T]> {
    return Object.values(enumObj) as Array<T[keyof T]>;
  }
}

export const TextDirection = {
  LTR: 'LTR',
  RTL: 'RTL',
} as const;

export type TextDirection = (typeof TextDirection)[keyof typeof TextDirection];

export enum Canon {
  OT = 'OT',
  NT = 'NT',
  DT = 'DT',
  AP = 'AP',
}

export enum Highlight {
  JESUS_SPEECH = 'JESUS_SPEECH',
  GOD_SPEECH = 'GOD_SPEECH',
  PROPHECY = 'PROPHECY',
  QUOTATION = 'QUOTATION',
}

export enum Role {
  ADMIN = 'ADMIN',
  MANAGER = 'MANAGER',
  USER = 'USER',
  VIEWER = 'VIEWER',
}

export enum Gender {
  MALE = 'MALE',
  FEMALE = 'FEMALE',
  OTHER = 'OTHER',
}
