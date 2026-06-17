public class UpdateContacts {
    
	@InvocableMethod
    public static void  UpdateContacts(List<ID> contacttransferid) {
		
		try{
			
			List<Contact> contactupdate = new List<Contact>(); 
			List<Excluded_Contacts__c> excludedcontactscreate = new List<Excluded_Contacts__c>();
			
			//SOQL1
			List<Contact_Transfer__c> contacttransferlist = [SELECT Id,	Brand__c, Country__c, PVIP__c, VIP_Diamond__c, Segment_VIP__c, VIP_Key_Account__c,	To_KAM__c, To_KAM_Profile__c, From_KAM_Profile__c FROM Contact_Transfer__c WHERE Id in :contacttransferid ];
			Contact_Transfer__c contacttransfer = contacttransferlist[0];
			
			//SOQL2
			List<Contact> contactlist =  [SELECT Id, Value_Segment__c,OwnerId, KAM_Profile__c, customerGuid__c FROM Contact WHERE Brand_Name__c = :contacttransfer.Brand__c AND Country__c = :contacttransfer.Country__c];
			//SOQL3
			List<Excluded_Contacts__c> exclusionrules = [SELECT Id, Name, Included_to__c, KAM__c, Active__c, Reason__c, Value_Segment__c FROM Excluded_Contacts__c WHERE  Excluded_From__c = :contacttransfer.From_KAM_Profile__c AND Brand__c = :contacttransfer.Brand__c AND Country__c = :contacttransfer.Country__c];
			
			
			//Update Contacts List
			for (Contact con : contactlist){
				if ((con.Value_Segment__c == 'VIP' && contacttransfer.Segment_VIP__c) || 
					(con.Value_Segment__c == 'VIP_KeyAccount' && contacttransfer.VIP_Key_Account__c) ||
					(con.Value_Segment__c == 'VIP_Diamond' && contacttransfer.VIP_Diamond__c)){
					if (con.KAM_Profile__c == contacttransfer.From_KAM_Profile__c){
						con.OwnerId = contacttransfer.To_KAM__c;
						con.KAM_Profile__c = contacttransfer.To_KAM_Profile__c;
						con.Is_Managed__c = true;
						con.KAM_Status__c = 'Active';
						con.Owner_Assignment_Date__c = date.today();
						contactupdate.add(con);	
					}		
				}
			}
			
			List<String> filterc = new List<String>();
			
			// Create new Excluded Contacts List
			for (Excluded_Contacts__c ec : exclusionrules){
					if ((ec.Value_Segment__c == 'VIP' && contacttransfer.Segment_VIP__c) || 
					(ec.Value_Segment__c == 'VIP_KeyAccount' && contacttransfer.VIP_Key_Account__c) ||
					(ec.Value_Segment__c == 'VIP_Diamond' && contacttransfer.VIP_Diamond__c)){
						Excluded_Contacts__c excl = new Excluded_Contacts__c();
						excl.Name = ec.Name;
						excl.KAM__c = ec.KAM__c;
						excl.Reason__c = ec.Reason__c;
						excl.Active__c = ec.Active__c;
						excl.Excluded_From__c = contacttransfer.To_KAM_Profile__c;
						excl.Included_to__c = ec.Included_to__c;
						excludedcontactscreate.add(excl);
					}
			}
					
			update contactupdate;
			insert excludedcontactscreate;
		}
		catch(Exception e){
			
		}
		
    }
}