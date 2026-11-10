// Internal owned-process registry. Does not authorize research collection.
export const INTEGRATION_ORIGIN = "LOCAL_ANVIL_INTEGRATION_DIAGNOSTIC_NOT_RESEARCH";
const ios = new WeakSet(), drivers = new WeakSet();
export const registerOwnedIntegrationIO = io => { ios.add(io); return io; };
export const isOwnedIntegrationIO = io => ios.has(io);
export const registerOwnedIntegrationDriver = driver => { drivers.add(driver); return driver; };
export const isOwnedIntegrationDriver = driver => drivers.has(driver);
