import datetime
from typing import Optional
from pydantic import BaseModel, field_validator

max_timestamp = 2147483647
max_integer = 2000000000
password_regex = r'(?=.*\d)(?=.*[a-z])(?=.*[A-Z])^[^ ]+$'
phone_code_regex = r'^[123456789]\d*$'  # first digit must be non-zero
phone_regex = r'^[0123456789]\d{4,}$'  # first digit CAN be non-zero
currency_regex = r'^[A-Z]{3,5}$'
country_regex = r'^[a-z]{2}$'  # alpha2 lowercased

uuid_regex = r'^[0-9a-fA-F]{8}\b-[0-9a-fA-F]{4}\b-[0-9a-fA-F]{4}\b-[0-9a-fA-F]{4}\b-[0-9a-fA-F]{12}$'
account_id_pattern = r'^\d{11}$'
date_format = "%d %B %Y"
time_format = "%H:%M, %d %B %Y"

min_epoch = datetime.utcfromtimestamp(0)
max_epoch = datetime.utcfromtimestamp(max_timestamp)


class UserInfo(BaseModel):
    password: str
    email: EmailStr
    phone: Optional[str]
    title: Optional[PersonTitle]
    first_name: Optional[str]
    last_name: Optional[str]
    country: Optional[str]

    @field_validator('email')
    def email_to_lower(cls, value):
        return value.lower()

class Config:
        fields = {
            'password': {'regex': password_regex, 'min_length': 8},
            'phone': {'regex': phone_regex},
            'first_name': {'max_length': 100},
            'last_name': {'max_length': 100},
            'country': {'regex': country_regex},
        }      