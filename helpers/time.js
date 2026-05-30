function secsToDuration(seconds) {
  const hours = Math.floor(seconds / 3600);
  const mins = Math.floor(seconds / 60 - hours * 60);
  const secs = Math.floor(seconds - mins * 60 - hours * 3600);

  return [hours, mins, secs];
}
