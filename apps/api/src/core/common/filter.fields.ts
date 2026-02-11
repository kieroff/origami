/* eslint-disable @typescript-eslint/no-explicit-any */
export function filterExtraFields(data: Record<string, any>, allowedFields: string[]): Record<string, any> {
  const filtered: Record<string, any> = {};
  for (const key of allowedFields) {
    if (key in data) {
      filtered[key] = data[key];
    }
  }
  return filtered;
}
