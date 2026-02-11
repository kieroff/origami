import { connect, NatsConnection, StringCodec, Subscription } from 'nats';
import { HarpiaEvent } from './event-schema';

export class NatsEventBus {
  private connection: NatsConnection | null = null;
  private sc = StringCodec();
  private subscriptions: Subscription[] = [];

  async connect(url: string = 'nats://localhost:4222'): Promise<void> {
    this.connection = await connect({ servers: url });
  }

  async publish(subject: string, event: HarpiaEvent): Promise<void> {
    if (!this.connection) throw new Error('NATS not connected');
    this.connection.publish(subject, this.sc.encode(JSON.stringify(event)));
  }

  async subscribe(
    subject: string,
    handler: (event: HarpiaEvent) => Promise<void>,
  ): Promise<Subscription> {
    if (!this.connection) throw new Error('NATS not connected');
    const sub = this.connection.subscribe(subject);
    this.subscriptions.push(sub);

    (async () => {
      for await (const msg of sub) {
        const event = JSON.parse(this.sc.decode(msg.data)) as HarpiaEvent;
        await handler(event);
      }
    })();

    return sub;
  }

  async disconnect(): Promise<void> {
    for (const sub of this.subscriptions) {
      sub.unsubscribe();
    }
    await this.connection?.close();
    this.connection = null;
  }
}
