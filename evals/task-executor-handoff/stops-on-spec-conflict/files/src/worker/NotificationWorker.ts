export class NotificationWorker {
  constructor(private prefs: { get(userId: string): Promise<{ email: boolean; slack: boolean }> }, private sender: { send(ch: string, n: Notification): Promise<void> }) {}
  async process(n: Notification) {
    // 送信直前に毎回ユーザー設定を読み直す
    const p = await this.prefs.get(n.userId);
    if (p.email) await this.sender.send("email", n);
    if (p.slack) await this.sender.send("slack", n);
  }
}
type Notification = { userId: string; body: string };
