global class Betsson_Contact_History_BATCH implements Database.Batchable<SObject>, Database.Stateful {
   
    public class HistoryWrapper {
        public Id ContactId;
        public String Field;
        public Object OldValue;
        public Object NewValue;
        public Datetime CreatedDate;
        public HistoryWrapper(Id cId, String f, Object oldV, Object newV, Datetime cd) {
            ContactId = cId;
            Field = f;
            OldValue = oldV;
            NewValue = newV;
            CreatedDate = cd;
        }
    }
    set<Id> contactIds;
    Integer cutoffDays,recordLimit;
   
    global Betsson_Contact_History_BATCH( Set<Id> contactIds, Integer cutoffDays, Integer limitValue) {  
        this.contactIds = contactIds;  
        this.cutoffDays = cutoffDays;    
        this.recordLimit = limitValue;
    }
   
    public String pvip_RecordTypeId        = UTIL_OrgSettings.getRecordTypeId_pvipOnContact();
                  
    global Database.QueryLocator start(Database.BatchableContext bc) {
 
        String q =
            'SELECT Id,PVIP_To_UserAccount_TimeStamp__c,Monthly_Segment__c,Brand_Group__c, RecordTypeId, CreatedDate ' +
            'FROM Contact ' +
            'WHERE RecordTypeId  =:pvip_RecordTypeId  ';
 
        if (contactIds != null && !contactIds.isEmpty())
            q += 'AND Id IN :contactIds ';
 
        q += 'ORDER BY CreatedDate DESC ';
 
        if (recordLimit != null && recordLimit > 0)
            q += 'LIMIT ' + recordLimit;
 
        return Database.getQueryLocator(q);
    }
   
    global void execute(Database.BatchableContext bc, List<Contact> scope) {
       
        Map<Id, Contact> scopeMap = new Map<Id, Contact>(scope);
        List<HistoryWrapper> historyList = new List<HistoryWrapper>();
       
        if (Test.isRunningTest()) {
 
            for (Contact c : scope) {
 
                if (c.Monthly_Segment__c != null && c.Monthly_Segment__c.startsWith('VIP'))
                    historyList.add(new HistoryWrapper(c.Id, 'Monthly_Segment__c', 'VIP_DIAMOND', c.Monthly_Segment__c, System.now().addDays(-5)));
 
                if (c.Monthly_Segment__c == 'Invalid')
                    historyList.add(new HistoryWrapper(c.Id, 'Monthly_Segment__c', 'VIP_DIAMOND', 'Invalid', System.now().addDays(-7)));
            }
 
        } else {
 
            for (ContactHistory ch : [
                SELECT ContactId, Field, OldValue, NewValue, CreatedDate
                FROM ContactHistory
                WHERE ContactId IN :scopeMap.keySet()
                AND Field IN ('Monthly_Segment__c')
                AND CreatedDate >= :System.now().addYears(-3)
                ORDER BY CreatedDate ASC
            ])
                historyList.add(new HistoryWrapper(ch.ContactId, ch.Field, ch.OldValue, ch.NewValue, ch.CreatedDate));
        }
       
        Map<Id, List<HistoryWrapper>> historyRecordsByContactId = new Map<Id, List<HistoryWrapper>>();
        for (HistoryWrapper h : historyList) {
            if (!historyRecordsByContactId.containsKey(h.ContactId)) {
                historyRecordsByContactId.put(h.ContactId, new List<HistoryWrapper>());
            }
            historyRecordsByContactId.get(h.ContactId).add(h);
        }
       
        Map<String, Set<String>> vipSegmentsByBrandGroup = UTIL_OrgSettings.get_VIP_SegmentsByBrandGroup();       
        Map<Id,DateTime> PVIP_To_UserAccount_TimeStamp = new Map<Id,DateTime>();
        for (Contact con : scope) {  
            if( historyRecordsByContactId.ContainsKey(con.Id)){
            for (HistoryWrapper h : historyRecordsByContactId.get(con.Id)) {
                if (h.Field == 'Monthly_Segment__c' && h.NewValue != null && con.Brand_Group__c != null &&  isValidSegment(String.valueOf(h.NewValue), con.Brand_Group__c, vipSegmentsByBrandGroup) && !isValidSegment(String.valueOf(h.OldValue), con.Brand_Group__c, vipSegmentsByBrandGroup)) {
                        PVIP_To_UserAccount_TimeStamp.put(con.Id, h.CreatedDate);
                        break;
                    }
            }
            }
             if((!PVIP_To_UserAccount_TimeStamp.ContainsKey(con.Id)) && isValidSegment(con.Monthly_Segment__c, con.Brand_Group__c, vipSegmentsByBrandGroup)){
                 PVIP_To_UserAccount_TimeStamp.put(con.Id, con.CreatedDate);
            }
        } 
       
        List<Contact> updates = new List<Contact>();
       
        for (Contact con : scope) {
            Contact upd = new Contact(Id = con.Id);
            if (PVIP_To_UserAccount_TimeStamp.containsKey(con.Id))
                upd.PVIP_To_UserAccount_TimeStamp__c = PVIP_To_UserAccount_TimeStamp.get(con.Id);
            updates.add(upd);
        }
       
        if (!updates.isEmpty()) {
            Database.update(updates, false);
        }
    }
   
    global void finish(Database.BatchableContext bc) {}
   
    public static Boolean isValidSegment(String monthlySegment, String brandGroup,
                                         Map<String, Set<String>> vipSegmentsByBrandGroup) {
                                             if (monthlySegment == null || brandGroup == null) return false;
                                             Set<String> segments = vipSegmentsByBrandGroup.get(brandGroup);
                                             return segments != null && segments.contains(monthlySegment);
                                         }
}