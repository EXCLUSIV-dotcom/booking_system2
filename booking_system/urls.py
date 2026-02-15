# booking_system/urls.py
from django.contrib import admin
from django.urls import path, include
from core.views import home_redirect

urlpatterns = [
    path('admin/', admin.site.urls),
    path('bookings/', include('core.urls')),
    path('', home_redirect, name='home'),
]