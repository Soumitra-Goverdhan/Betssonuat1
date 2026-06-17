/* 
About
------
Description: test class that covers the scenarios in Techsson_Settings_SVC
Created Date: Apr 2024

History
-------
Created : Apr 2024 Jyothirmai M

*/
@isTest
public with sharing class Techsson_Settings_SVC_TEST {
    public static testmethod void Test_Techsson_Settings_SVC(){
        Set<String> conFieldsToValidate=Techsson_Settings_SVC.getContactFieldsToValidate();
        Set<String> keys=Techsson_Settings_SVC.getTechssonAttributeskeys();
        Map<String, TechssonRequestAttribute__mdt> techssonAttributesByDevName=Techsson_Settings_SVC.getTechssonAttributes();
        Map<String, String> countryIdCountryCode=Techsson_Settings_SVC.getCountryIdCountryCode();
        Map<String, String> brandIdByPlatformId=Techsson_Settings_SVC.getBrandIdByPlatformId();
    }
}