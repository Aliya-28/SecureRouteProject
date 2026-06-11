trigger CaseTrigger on Case (before insert, after insert) {
    
    // Context 1: Assigning drivers before writing data to disk
    if (Trigger.isBefore && Trigger.isInsert) {
        CaseTriggerHandler.assignHubDrivers(Trigger.new);
    }
    
    // Context 2: Firing the API Callout after the record gets a permanent ID
    if (Trigger.isAfter && Trigger.isInsert) {
        CaseTriggerHandler.triggerLogisticsCallout(Trigger.new);
    }
}