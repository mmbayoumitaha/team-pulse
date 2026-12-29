/**
 * The overdue decision, kept out of the sweep so it can be tested on its own.
 *
 * The sweep runs every hour, so the question is never "is this overdue" alone -
 * it is "has this just crossed". A task is announced once: its status moves to
 * overdue, and the marker below keeps it quiet even if someone reopens it.
 */
export function isNewlyOverdue(task, today) {
  if (task.type !== 'core') return false;
  if (['pendingReview', 'approved', 'overdue'].includes(task.status)) {
    return false;
  }
  if (task.overdueNotifiedAt) return false;
  const due = dayOf(task.dueDate);
  return Boolean(due) && due < today;
}

/** The calendar day of a Firestore timestamp, in the team's time zone. */
export function dayOf(value) {
  if (!value) return '';
  if (typeof value === 'string') return value.slice(0, 10);
  if (value && typeof value === 'object' && value.seconds) {
    return new Date(value.seconds * 1000).toISOString().slice(0, 10);
  }
  return '';
}
