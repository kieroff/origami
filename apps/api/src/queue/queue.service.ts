import { Injectable, OnModuleDestroy, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Queue, Worker, Job, type JobsOptions } from 'bullmq';

@Injectable()
export class QueueService implements OnModuleDestroy {
  private readonly logger = new Logger(QueueService.name);
  private readonly queues = new Map<string, Queue>();
  private readonly workers = new Map<string, Worker>();

  constructor(private readonly config: ConfigService) {}

  private getRedisConnection() {
    return {
      host: this.config.get<string>('REDIS_HOST', 'localhost'),
      port: this.config.get<number>('REDIS_PORT', 6379),
    };
  }

  getQueue(name: string): Queue {
    if (!this.queues.has(name)) {
      const queue = new Queue(name, {
        connection: this.getRedisConnection(),
      });
      this.queues.set(name, queue);
    }
    return this.queues.get(name)!;
  }

  async addJob<T>(
    queueName: string,
    jobName: string,
    data: T,
    opts?: JobsOptions,
  ): Promise<Job<T, unknown, string>> {
    const queue = this.getQueue(queueName);
    return queue.add(jobName, data, opts) as Promise<Job<T, unknown, string>>;
  }

  registerWorker<T>(queueName: string, processor: (job: Job<T>) => Promise<void>): Worker {
    const worker = new Worker(queueName, processor, {
      connection: this.getRedisConnection(),
    });

    worker.on('completed', (job) => {
      this.logger.log(`Job ${job.id} completed on queue ${queueName}`);
    });

    worker.on('failed', (job, err) => {
      this.logger.error(`Job ${job?.id} failed on queue ${queueName}: ${err.message}`);
    });

    this.workers.set(queueName, worker);
    return worker;
  }

  async onModuleDestroy() {
    for (const [, queue] of this.queues) {
      await queue.close();
    }
    for (const [, worker] of this.workers) {
      await worker.close();
    }
  }
}
