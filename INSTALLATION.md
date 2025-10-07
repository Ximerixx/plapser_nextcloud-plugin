# Plapser Calendar Sync - Installation Guide

## Quick Installation

1. **Copy the plugin to your Nextcloud apps directory:**
   ```bash
   cp -r /root/plapser_nextcloud-plugin /path/to/nextcloud/apps/plapser_calendar
   ```

2. **Install dependencies:**
   ```bash
   cd /path/to/nextcloud/apps/plapser_calendar
   composer install --no-dev --optimize-autoloader
   ```

3. **Enable the app:**
   ```bash
   php occ app:enable plapser_calendar
   ```

4. **Configure the plugin:**
   - Go to **Settings** → **Administration** → **Plapser Calendar Sync**
   - Set your API domain (default: `https://api.durka.su`)
   - Add group mappings

## Detailed Configuration

### 1. Admin Panel Setup

Access the admin panel at: **Settings** → **Administration** → **Plapser Calendar Sync**

#### Default API Configuration
- Set the default API domain for your Plapser instance
- Default: `https://api.durka.su`
- This can be overridden per group mapping

#### Group Mappings
1. **Test Connection**: Verify API connectivity
2. **Select Nextcloud Group**: Choose from existing groups
3. **Select External Group**: Choose from API-available groups
4. **Optional Subgroup**: Filter by subgroup (1 or 2)
5. **Add Mapping**: Save the configuration

### 2. API Requirements

Your Plapser API must support:
- `GET /gen?group={group}&type=json-week&date={date}` - Schedule data
- `GET /api/groups` - Available groups list
- Optional: `GET /api/teachers` - Available teachers

### 3. Background Sync

The plugin runs automatically every hour to:
- Fetch fresh schedule data from the API
- Update group calendars with new events
- Preserve past events (doesn't modify historical data)

## Troubleshooting

### Common Issues

1. **"Connection failed" error:**
   - Check if your API domain is correct
   - Verify network connectivity from Nextcloud server
   - Ensure the API server is running and accessible

2. **"No groups available":**
   - Test the API connection first
   - Check if `/api/groups` endpoint returns data
   - Verify API server status

3. **Calendar not created:**
   - Ensure the group has at least one member
   - Check that Calendar app is enabled in Nextcloud
   - Review Nextcloud logs for permission errors

4. **Events not appearing:**
   - Check if background jobs are running
   - Verify group mapping configuration
   - Test API response format manually

### Manual Testing

Test the API manually:
```bash
curl "https://api.durka.su/gen?date=2025-01-21&group=ИС2-244-ОБ&type=json&subgroup=1"
```

### Logs

Check Nextcloud logs:
```bash
tail -f /path/to/nextcloud/data/nextcloud.log | grep plapser
```

## Features

✅ **Lightweight**: Minimal server resource usage  
✅ **Admin Integration**: Full Nextcloud admin panel integration  
✅ **Group Mapping**: Link Nextcloud groups to external groups  
✅ **Configurable API**: Support for different API domains  
✅ **Automatic Sync**: Hourly background synchronization  
✅ **Shared Calendars**: Group-shared calendars  
✅ **Event Preservation**: Past events remain untouched  
✅ **Subgroup Support**: Optional subgroup filtering  

## API Response Format

The plugin expects JSON in this format:
```json
{
  "2025-01-21": {
    "date": "21 января 2025",
    "dayOfWeek": "Вторник", 
    "lessons": [
      {
        "time": "09:00 - 10:30",
        "type": "лек.",
        "name": "Математика",
        "subgroup": "1",
        "classroom": "Ауд. 101",
        "teacher": "Иванов И.И."
      }
    ]
  }
}
```

## Support

For issues:
1. Check the logs first
2. Verify API connectivity
3. Test group mappings
4. Create an issue with detailed error information
