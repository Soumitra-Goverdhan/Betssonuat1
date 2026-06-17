public class FindKAMOwner {
    
    // Find the Owner if no Contact exists
    public static String FindOwner(Transactional_Input__c trin, String BrandId , String CountryId){
        List<String> kpId = new List<String>();
        List<KAM_Profile_Brand__c> kpblist;
        List<KAM_Profile_Country__c> kpclist;       
        List<KAM_Profile__c> kpfoundlist = new List<KAM_Profile__c>();
        List<KAM_Profile__c> kplist;
        List<KAM_Profile_Profile_Exclusion_Rules__c> perlist;
        boolean exclusionfound = false;
        
        //find possible KAM Profile IDs by matching KPBrand with KPCountry
        kpblist = [SELECT Id, KAM_Profile__c 
        		   FROM KAM_Profile_Brand__c 
        		   WHERE Brand__c = :BrandId];
       
        kpclist = [SELECT Id, KAM_Profile__c 
                   FROM KAM_Profile_Country__c 
                   WHERE Country__c = :CountryId];
        
        for(KAM_Profile_Brand__c kpb : kpblist){
            for (KAM_Profile_Country__c kpc : kpclist){
                if (kpb.KAM_Profile__c == kpc.KAM_Profile__c){
                    kpId.add(kpb.KAM_Profile__c);
                }   
            }
        }

        //Get KAM Profile records for related IDs
        kplist = [SELECT Id, Manage_VIP_Customers__c, Manage_VIP_Diamonds_Customers__c, Manage_VIP_Key_Account_Customers__c, KAM__c, Active__c 
        		  FROM KAM_Profile__c 
        		  WHERE Id in :kpId AND RecordType.Name='KAM Profile'];

        perlist = [SELECT Id, KAM_Profile__c, Exclude_VIP__c, Exclude_VIP_DM__c, Exclude_VIP_KA__c 
        		   FROM KAM_Profile_Profile_Exclusion_Rules__c 
        		   WHERE Active__c = true AND Brand_Name__c = :BrandId AND Country_Name__c = :CountryId AND KAM_Profile__c in :kpId];
            
        //for each KAM Profile - check value segment
        for(KAM_Profile__c kp : kplist){
            exclusionfound = false;
            //if value segment matches
            if ((kp.Manage_VIP_Customers__c && trin.Value_Segment__c == 'VIP')
                  || (kp.Manage_VIP_Key_Account_Customers__c && trin.Value_Segment__c == 'VIP_KeyAccount')
                  || (kp.Manage_VIP_Diamonds_Customers__c && trin.Value_Segment__c == 'VIP_Diamond')){
                                            
                if(perlist.size() >0){                                              
                    //check if profile exclusion rule exists for segment/profile
                    for(KAM_Profile_Profile_Exclusion_Rules__c kppexr : perlist){
                    	  if (kppexr.KAM_Profile__c == kp.Id && ((kppexr.Exclude_VIP__c && kppexr.Exclude_VIP_KA__c && kppexr.Exclude_VIP_DM__c)||(((kppexr.Exclude_VIP__c && trin.Value_Segment__c == 'VIP')|| (kppexr.Exclude_VIP_KA__c && trin.Value_Segment__c == 'VIP_KeyAccount')|| (kppexr.Exclude_VIP_DM__c && trin.Value_Segment__c == 'VIP_Diamond'))))){
	                                exclusionfound=true;
	                                break;
	                        }                           
                    }
                }
                
                if (!exclusionfound){
                    System.debug('exclusion not found');
                    // add to Potential KAM Profile Assignment List
                    kpfoundlist.add(kp);
                }
             }
             else{
                kpfoundlist.add(kp);
             }
        }
        
        //If no KAM Profiles found with value segment match
        if (kpfoundlist.size() == 0){
            for(KAM_Profile__c kpkp : kplist){
                kpfoundlist.add(kpkp);
            }
        }
        
        // No KAM profile found - return CCRM Id
        if(kpfoundlist.size() == 0){
            return '00524000007TcfYAAS';
        }
        else if (kpfoundlist.size() == 1){
            return kpfoundlist[0].KAM__c;
        }
        else if (kpfoundlist.size() >1){
            //Trigger Round Robin Assignment
            Integer contactcount = 10000;
            String kapId = '';
            
            System.debug(kpfoundlist.size());
            
            //Count Contact records for each KAM Profile in RR list
            //SOQL9
            AggregateResult[] kpcount = [SELECT Count(Id)amt, KAM_Profile__c 
            							 FROM Contact 
            							 WHERE KAM_Profile__c in :kpfoundlist 
            							 GROUP BY KAM_Profile__c];
            
            for(AggregateResult ar : kpcount){
                if (Integer.valueOf(ar.get('amt')) < contactcount){
                    contactcount = Integer.valueOf(ar.get('amt'));
                    kapId = String.valueOf(ar.get('KAM_Profile__c'));
                }
            }
            
            //For KAM Profile with smallest Contact count 
            for (KAM_Profile__c kamprof : kpfoundlist){
                if (kamprof.Id == kapId){
                    return kamprof.KAM__c;                  
                }
            }
        }
        
        return '00524000007TcfYAAS';

    }
}