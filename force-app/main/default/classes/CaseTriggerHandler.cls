public class CaseTriggerHandler {
    
    public static void assignHubDrivers(List<Case> newCases) {
        // Step A: Collect unique destination hubs from incoming cases
        Set<String> uniqueHubs = new Set<String>();
        for (Case c : newCases) {
            if (c.Destination_Hub__c != null) {
                uniqueHubs.add(c.Destination_Hub__c);
            }
        }
        
        // Performance guardrail
        if (uniqueHubs.isEmpty()) { return; }
        
        // Step B: Query active users whose Department matches those hubs
        List<User> hubUsers = [SELECT Id, Department FROM User 
                               WHERE IsActive = true AND Department IN :uniqueHubs];
                               
        // Step C: Map the Hub Name to the corresponding User ID
        Map<String, Id> hubToUserMap = new Map<String, Id>();
        for (User u : hubUsers) {
            hubToUserMap.put(u.Department, u.Id);
        }
        
        // Step D: Iterate through incoming cases and assign ownership
        for (Case c : newCases) {
            if (hubToUserMap.containsKey(c.Destination_Hub__c)) {
                c.OwnerId = hubToUserMap.get(c.Destination_Hub__c);
            }
        }
    }

    //  NEW METHOD: This handles firing off the asynchronous network request
    public static void triggerLogisticsCallout(List<Case> savedCases) {
        Set<Id> caseIdsForApi = new Set<Id>();
        
        for (Case c : savedCases) {
            // Only fetch an ETA if a destination hub was actually specified
            if (c.Destination_Hub__c != null) {
                caseIdsForApi.add(c.Id);
            }
        }
        
        // If we found valid records, hand them off to our background thread service
        if (!caseIdsForApi.isEmpty()) {
            LogisticsIntegrationService.fetchDeliveryETA(caseIdsForApi);
        }
    }
}