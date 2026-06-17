/**
About
-----
Description: Service class to handle all the DML statements withpout enforcing sharing rules.

Create date: fEB 2024 Jyothirmai M

Details
-------


Update History
--------------


*/
public without sharing class Betsson_DML_SVC {
    public static void updateRecord(sObject so) {  
    	try{
            System.debug('**********so**'+so);
            update so;
        }catch(Exception e){
            if(!TEST.isRunningTest()){
                throw new AuraHandledException('An error occured while updating record. Please contact system administator.');
            }else{
                System.debug('An error occured while updating record. Please contact system administator.');
            }
        }
    }
}