# core/urls.py
from django.urls import path
from . import views

urlpatterns = [
    path('', views.booking_list, name='booking_list'),
    path('login/', views.login_view, name='login'),
    path('logout/', views.logout_view, name='logout'),
    path('add/', views.booking_create, name='booking_add'),
    path('edit/<int:pk>/', views.booking_edit, name='booking_edit'),
    path('delete/<int:pk>/', views.booking_delete, name='booking_delete'),
    path('export/csv/', views.export_bookings_csv, name='export_csv'),  # ← новая строка
]