package queue

import "github.com/hibiken/asynq"

type Client struct {
	client *asynq.Client
}

func NewClient(redisAddr string) *Client {
	c := asynq.NewClient(asynq.RedisClientOpt{Addr: redisAddr})
	return &Client{client: c}
}

func (c *Client) Enqueue(task *asynq.Task) (*asynq.TaskInfo, error) {
	return c.client.Enqueue(task)
}

func (c *Client) Close() {
	c.client.Close()
}
