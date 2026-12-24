export const GENERIC_ERROR = "Something went wrong. Please try again.";

/** Text for a failed response: keeps the backend's plain 4xx messages, hides codes, JSON and HTML. */
export function responseErrorMessage(response: Response, body: string): string {
  const text = body.trim();
  const isReadable = text !== "" && !text.startsWith("{") && !text.startsWith("<");
  return response.status < 500 && isReadable ? text : GENERIC_ERROR;
}

/** Text for a caught error: hides browser-generated network and parsing errors. */
export function caughtErrorMessage(err: unknown): string {
  const isTechnical = err instanceof TypeError || err instanceof SyntaxError;
  return err instanceof Error && !isTechnical ? err.message : GENERIC_ERROR;
}
