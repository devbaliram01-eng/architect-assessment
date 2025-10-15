public with sharing class FacilityLocatorController1 {
    @AuraEnabled(cacheable=true)
    public static List<Account> getNearbyFacilities(Id facilityId, Double distanceInMiles) {
        System.debug('facilityId: ' + facilityId);
        System.debug('distanceInMiles: ' + distanceInMiles);

        if (facilityId == null || distanceInMiles == null || distanceInMiles <= 0) {
            return new List<Account>();
        }
        
        // Query current account with geolocation
        Account currentAccount = [SELECT Id, Name, Account_Type__c, Cms_Longitude__Latitude__s, Cms_Longitude__Longitude__s 
                                    FROM Account WHERE Id = :facilityId LIMIT 1];
        
        if (currentAccount.Cms_Longitude__Latitude__s == null || currentAccount.Cms_Longitude__Longitude__s == null) {
            return new List<Account>();
        }
        
        // Extract latitude & longitude
        Double latitude  = currentAccount.Cms_Longitude__Latitude__s;
        Double longitude = currentAccount.Cms_Longitude__Longitude__s;

         // If you want inclusive boundary, add a very small epsilon
        Double radiusForQuery = distanceInMiles + 0.000001;
        
        // Query nearby facilities
        List<Account> nearbyAccounts = [
            SELECT Id,
                   Name,
                   Account_Type__c,
                   Cms_Longitude__Latitude__s,
                   Cms_Longitude__Longitude__s,
                   DISTANCE(Cms_Longitude__c, GEOLOCATION(:latitude, :longitude), 'mi') Distance__c
            FROM Account
            WHERE Account_Type__c = 'Facility'
              AND Id != :facilityId
              AND DISTANCE(Cms_Longitude__c, GEOLOCATION(:latitude, :longitude), 'mi') < :radiusForQuery
            ORDER BY DISTANCE(Cms_Longitude__c, GEOLOCATION(:latitude, :longitude), 'mi')
            LIMIT 1000
        ];

        System.debug('nearbyAccounts: ' + nearbyAccounts);
        
        return nearbyAccounts;
    }
}