export function createRunGuard(): { issue(id: string): void; acceptEnd(id: string): boolean; acceptStage(id: string): boolean };
