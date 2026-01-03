require('dotenv').config();
const express = require('express');
const cors = require('cors');
const morgan = require('morgan');
const usersRouter = require('./routes/users');

const app = express();

app.use(cors());
app.use(express.json({ limit: '1mb' }));
app.use(morgan('tiny'));

app.use('/api/v1/users', usersRouter);

app.get('/health', (req, res) => {
  res.json({ status: 'ok' });
});

app.use((err, req, res, next) => {
  console.error('Unhandled error:', err);
  res.status(500).json({ error: 'Internal server error.' });
});

const port = Number(process.env.PORT ?? 4000);
app.listen(port, () => {
  console.log(`MailerX backend listening on port ${port}`);
});
