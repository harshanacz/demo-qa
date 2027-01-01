// The application filters and shows dates in Sri Lanka time.
const sriLankaDay = (offset = 0) =>
  new Date(Date.now() + offset * 86400000).toLocaleDateString('en-CA', { timeZone: 'Asia/Colombo' });

module.exports = { sriLankaDay };
