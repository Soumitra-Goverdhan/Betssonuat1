global class RefreshTransactionalInput implements Schedulable {
    
    // to run every 14 days starting 5th May at 9AM
    public static String CRON_EXP = '0 0 9 05/14 MAY ? 2018';
    
    global void execute(SchedulableContext sc){ 
        refreshBigWinners();
    }
    
    public void refreshBigWinners(){
        List<Transactional_Input__c> trinupdate = new List<Transactional_Input__c>();
        Map<String, String> contactMap = new Map<String,String>();
        Map <String, String> brandMap = new Map<String,String>();
        Map <String, String> countryMap = new Map<String,String>();
        
        
        //SOQL1
        List<Transactional_Input__c> trin = [SELECT Id, Contact__c, Customer_GUID__c,Brand__c, Brand_Id__c, CountryCode__c, Country__c
                                            FROM Transactional_Input__c
                                            WHERE (Contact__c = null AND (Customer_GUID__c != null OR Customer_GUID__c !='')) OR Brand__c = null OR Country__c = null];
      
       
        //SOQL2
        List<Contact> cons = [SELECT Id, customerGuid__c   
                              FROM Contact 
                              WHERE CreatedDate= LAST_N_DAYS:30];
        
        for(Contact c : cons){
        	contactMap.put(c.customerGuid__c, c.Id);        		
        }   
                        
        //SOQL3
        List<Brand__c> brands = [SELECT Id,Brand_ID_Platform__c
                                 FROM Brand__c
                                 WHERE Status__c= 'Active'];
    
    	for(Brand__c br : brands){
        	brandMap.put(br.Brand_ID_Platform__c, br.Id);        		
        } 
        
        //SOQL4
        List<Country__c> countries = [SELECT Id,Country_Code__c
                                      FROM Country__c];
        
        for(Country__c country : countries){
        	countryMap.put(country.Country_Code__c, country.Id);        		
        } 
        
                       
        for (Transactional_Input__c tr : trin){
            if (tr.Contact__c == null && contactMap.containsKey(tr.Customer_GUID__c)){
            	tr.Contact__c = contactMap.get(tr.Customer_GUID__c);
                /*for (Contact c : cons){ 
                    if (c.customerGuid__c == tr.Customer_GUID__c){
                        tr.Contact__c = c.Id;
                        break;
                    }
                }*/
            }
            if (tr.Brand__c == null && brandMap.containsKey(tr.Brand_Id__c)){
                tr.Brand__c = brandMap.get(tr.Brand_Id__c);
                /*for (Brand__c br : brands){ 
                    if (br.Brand_ID_Platform__c == tr.Brand_Id__c){
                        tr.Brand__c = br.Id;
                        break;
                    }
                }
                */
            }
            if (tr.Country__c == null && countryMap.containsKey(tr.CountryCode__c)){
            	tr.Country__c = countryMap.get(tr.CountryCode__c);
            	/*
                for (Country__c country : countries){   
                    if (country.Country_Code__c == tr.CountryCode__c){
                        tr.Country__c = country.Id;
                        break;
                    }
                }*/
            }
            trinupdate.add(tr);
        }
        
        update trinupdate;
    }
}